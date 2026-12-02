# Decision Log

Format: date, decision, reason. Newest first within each section. Agents add entries here instead of changing the spec.

## Proposed (awaiting owner approval)

None.

## Accepted

**2026-12-02: Review fixes for deliverables 2 and 3, and notes for later deliverables.**
Requested by the owner after reviewing deliverables 2 and 3.
- `tenants` is under RLS too (migration `tenant_row_level_security`): enabled, forced, and a `tenant_isolation` policy on its own key, `"id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid`, for both USING and WITH CHECK. `app_user` has SELECT and UPDATE on `tenants` only. Tests: tenant B's context cannot read (by id or slug) or update tenant A's row, cannot change its own row's id to another tenant's, gets no rows without a tenant context, and cannot insert tenants. The migration test now covers `tenants` alongside every table with `tenantId`, and also asserts that the migration role is neither a superuser nor `BYPASSRLS`.
- Tenants are created with `npm run tenant:create -- --name "<name>" --slug <slug> --timezone <IANA timezone>` (backend repo, `src/cli/create-tenant.ts`, after `npm run build`). It connects with `MIGRATION_DATABASE_URL`, because `app_user` cannot insert tenants. It validates the input, generates the tenant id, sets it as the tenant context (required by the forced policy), and writes the tenant and a `tenant.created` audit entry (actor `SYSTEM`) in one transaction. The image contains the compiled CLI, so it can run as a one-off container next to `migrate`. The test helpers create tenants the same way.
- `infra/postgres/init/01-roles.sh` no longer sets default privileges. `app_user`'s table privileges come only from migrations. Verified on a fresh volume: no default privileges, all migrations apply, and all tests pass.
- `PROJECT_SPEC.md` Section 5.1 (the column is `tenantId`; `tenants` is isolated by `id`; punches are append-only too), Section 6.2 (the accepted enum and `timestamptz` changes, including `Tenant` timestamps), and Section 6.3 (the `NULLIF` policy, the tenants rule, roles, and provisioning) were updated.

Notes for later deliverables:
- **Attendance (deliverable 8):** punches are append-only, so the flagged-queue decisions in Section 8.3.5 (approve, reject, comment) go in a separate `PunchReview` table (tenant-scoped, under RLS, audited), not in updates to `punches`.
- **Retention (Section 8.3.6):** the job that deletes or anonymizes coordinates after the retention period gets its own limited role later, with only the privileges it needs on `punches` (for example, UPDATE on `lat` and `lng`), instead of widening `app_user`.
- **Sessions (deliverable 4):** the session cookie token has the format `<tenantId>.<random>`. The backend reads the tenant id from the token, opens `withTenant` for that tenant, and looks up the session by the hash of the whole token. A token edited to name another tenant matches no session there. The tenant id in the token is not secret.
- **Lookups before a tenant context exists:** narrow `SECURITY DEFINER` functions, owned by the migration role, with a fixed `search_path`, executable by `app_user`. One resolves a tenant slug to its id (and status) at login. One lists active tenant ids for the worker's scheduled jobs. They return only those columns, and the policies stay as they are.

**2026-12-02: Data model details that differ from the wording of `PROJECT_SPEC.md` Sections 6.2 and 6.3 (deliverables 2 and 3).**
Proposed by the agent and approved by the owner. Sections 5.1, 6.2, and 6.3 now match.
- The `tenant_isolation` policy compares `"tenantId"` with `NULLIF(current_setting('app.tenant_id', true), '')::uuid`, not `current_setting(...)::uuid`. After a transaction-local `set_config` ends, Postgres leaves the setting as an empty string on that connection, not NULL. On a pooled connection, any later query without a tenant context would then fail with "invalid input syntax for type uuid" instead of returning no rows. A test covers this case.
- `Punch.flags` is `PunchFlag[]` (`LOW_ACCURACY`, `OUTSIDE_GEOFENCE`, `CLOCK_SKEW`, `IMPOSSIBLE_TRAVEL`, `STATIC_LOCATION`, `MOCK_SUSPECTED`) and `AuditLog.actorType` is the `ActorType` enum, not `String[]` and `String`. Section 6.1 requires enums for enum values, and both are closed sets from Sections 8.3.2 and 6.2. `AuditLog.action`, `AuditLog.entityType`, `Notification.type`, and `RolePermission.permission` stay strings because they are open-ended keys, validated in code.
- `consentAt`, `computedAt`, and `deletedAt` are `timestamptz`, as Section 6.1 requires for all timestamps. Section 6.2 left them without `@db.Timestamptz`.
- `Punch` and `AuditLog` are append-only in the database as well: `app_user` has only SELECT and INSERT on `punches` and `audit_logs`. The spec says punches are never updated, and the owner asked for INSERT and SELECT only on `audit_logs`. The cross-tenant update test for `Punch` therefore checks two things: `app_user` is refused (permission denied), and the owner role, which has UPDATE and is subject to RLS through FORCE, matches no rows in another tenant. The retention job in Section 8.3.6 gets its own limited role (see the review fixes entry).

**2026-12-02: Schema, migrations, and tenant context choices where the spec is silent (deliverables 2 and 3).**
- Table names are snake_case plurals through `@@map` (`audit_logs`, `punches`, and so on), to match `AGENTS.md` ("the `audit_logs` table"). Column names keep the Prisma field names, so the policy reads `"tenantId"` as in Section 6.3.
- The 22 models in Section 6.2's "Also defined" list take their fields from Section 8. Examples: `User` gained `departmentId`, `teamId`, `failedLoginCount`, `lockedAt`, `mfaEnabledAt`, and `notificationPrefs`; `Site` gained `legalEntityId`, `address`, and `outsideFencePolicy` (null uses the tenant default); `Task` gained `archivedAt`. Shift times are minutes after local midnight (`startMinute`, `endMinute`), because the times have no date or timezone. Later deliverables may add columns, backward compatibly.
- Every tenant-scoped model has a `tenant` relation and an index that starts with `tenantId`. Every foreign key column has a relation with a back-relation. `AuditLog.actorId` has no foreign key, because the actor can be the system or, in Phase 2, an API key. Referential actions are Prisma's defaults (RESTRICT, or SET NULL for optional relations), except `RolePermission` and `TaskWatcher`, which cascade from their role and task. Unique constraints from Section 6.2 are kept as written (`[userId, idempotencyKey]`, `[userId, workDate]`).
- Foreign keys reference `id` only, not `(tenantId, id)`. Composite tenant foreign keys would stop a row from pointing at another tenant's row at the database level, but Prisma cannot combine a required `tenantId` with an optional relation. Under RLS a service cannot see another tenant's rows, so it cannot look up an ID it then references. Revisit if a module accepts foreign IDs without loading them first.
- Migrations: `init` (generated), then `row_level_security`, `app_user_privileges`, and `tenant_row_level_security` (created with `prisma migrate dev --create-only` and written by hand). The policy list is explicit, one block per table, so reviews see each table. A migration test fails if `tenants` or any table with a `tenantId` column lacks RLS enabled, FORCE, or the exact `tenant_isolation` policy for all roles.
- `app_user` is a cluster role with a password, so migrations cannot create it without giving the owner CREATEROLE and putting a password in a migration. The backend repo's `scripts/provision-database.sql` creates both roles and the database, run once as a superuser. CI runs it with random passwords. The `app_user_privileges` migration fails if `app_user` is missing or has SUPERUSER, BYPASSRLS, CREATEROLE, or CREATEDB. It then revokes all existing and default privileges and grants explicitly: SELECT on `tenants` (UPDATE was added by `tenant_row_level_security`), SELECT and INSERT on `punches` and `audit_logs` (plus USAGE on `audit_logs_id_seq`), and SELECT, INSERT, UPDATE, and DELETE on the other 27 tables. Nothing is granted on `_prisma_migrations`. A test checks these grants table by table, so a new table without a grant fails CI.
- `infra/postgres/init/01-roles.sh` (root repository) creates the same roles locally, plus CREATEDB for the owner. Its default privileges were removed in the review fixes. The migration still revokes any defaults, for databases created before that.
- `PrismaService` wraps a private `PrismaClient` (driver adapter `@prisma/adapter-pg`) and exposes only `withTenant`, so the app has no way to query tenant tables outside a tenant transaction. `withTenant` rejects a tenant ID that is not a UUID before opening a transaction, and passes it to `set_config` as a bound parameter. Lookups before the tenant is known (login slug, session, worker) are designed in the review fixes entry.
- Database tests run in the e2e project. A Vitest global setup creates a fresh database (`tasktracker_test_<random>`), applies all migrations with `prisma migrate deploy` as the owner role, and drops the database afterwards, so every run tests the migrations on a fresh database. It reads `MIGRATION_DATABASE_URL` and `DATABASE_URL` and fails with a clear message if either is missing. The owner role needs CREATEDB, which the local init script and CI give it. Backend CI runs a `postgres:16.16-bookworm` service bound to `127.0.0.1` on the runner.
- No new dependencies. `@prisma/adapter-pg` was already pinned at scaffold time.

**2026-12-02: Local app folders are named after their repositories, and docs name code by repo.**
Approved by the owner after the first push. The local folders `frontend` and `backend` were renamed to `task-tracker-frontend` and `task-tracker-backend`, so a plain `git clone` of each repository gives the right folder.
- Docs name code locations by repository and a path from that repository's root, for example "backend repo, `src/geo`" and "frontend repo, `components/slide-track`". Folder names appear only where the local layout itself is the subject: the root `.gitignore`, the clone layout in `PROJECT_SPEC.md` Section 4 and `README.md`, setup commands, and the app `AGENTS.md` files. A doc path then stays correct whatever folder a repository is cloned into.
- Updated: the root `.gitignore`, `.github/workflows/ci.yml` (comment), `AGENTS.md` in all three repositories, `README.md`, `PROJECT_SPEC.md`, `docs/DESIGN.md`, `docs/PHASES.md`, and earlier entries in this log. `infra/docker-compose.yml`, the Dockerfiles, the lefthook configs, the app workflows, and the `.env.example` files had no references to the folders. The apps refer only to `../` (the root repository), so no code changed.
- Checked with `git grep -nE "(^|[^-])(frontend|backend)/"` in each repository, which returns nothing.

**2026-12-02: Three git repositories instead of one.**
Decided by the owner before the first commit. Reason: the frontend and backend are already separate deployables with separate `package.json` files and Dockerfiles. Separate repositories give each its own CI, history, access control, and image pipeline. They also make the HTTP contract the only coupling, which the mobile apps in Phase 3 depend on.
- `task-tracker` (the `task-tracker/` folder) holds docs, `infra/`, `AGENTS.md`, and `PROJECT_SPEC.md`. Its `.gitignore` excludes `/task-tracker-frontend/` and `/task-tracker-backend/`.
- `task-tracker-frontend` is cloned into `task-tracker/task-tracker-frontend/`, and `task-tracker-backend` into `task-tracker/task-tracker-backend/`. The `../` paths in the app `AGENTS.md` files rely on this layout. No submodules: the root repository does not record which app commits belong together. Deployments do that by naming images by Git SHA (`PROJECT_SPEC.md` Section 13.3).
- Each repository has its own `.gitignore` (only `.env.example` files are committed), `.gitattributes` (`* text=auto eol=lf`; nested repositories do not inherit the root file), `lefthook.yml`, and `.github/workflows/ci.yml`. The single root workflow was split: root CI runs actionlint, Compose validation, and gitleaks. Each app's CI runs lint, typecheck, unit and e2e tests, build, dependency audit, gitleaks, and the Docker image job.
- The app `AGENTS.md` files are short pointers to `../AGENTS.md` and `../PROJECT_SPEC.md` (the frontend also points to `../docs/DESIGN.md`). The frontend file keeps the block that `next dev` manages, because Next.js re-adds it whenever it is missing.
- All three repositories use `main` as the default branch. The root repository had been initialized on `master` with no commits, and was switched before any commit.
- Cross-repository changes are one pull request per repository, merged backend first, then the frontend pulls the new OpenAPI pin.
- `PROJECT_SPEC.md` Sections 4, 13, and 14, `AGENTS.md`, and `README.md` were updated.

**2026-12-02: OpenAPI contract between the repositories.**
- Backend: `npm run openapi:export` (`src/export-openapi.ts`) writes `openapi.json` from the built app. It creates the Nest app in preview mode, so no database or Redis connection is made, and it uses the same document builder the running app serves (`src/openapi.ts`). An e2e test checks that the exported document equals the one served at `/api/v1/openapi.json`. CI uploads it as the `openapi-<commit>` artifact (90-day retention) through `actions/upload-artifact` v7.0.2, pinned by SHA. `openapi.json` is gitignored in the backend.
- Frontend: `openapi/openapi.json` is the pinned copy, and `openapi/source.json` records the backend commit and the file's SHA-256. `npm run api:pull -- --sha <commit>` downloads that commit's artifact with the GitHub CLI (`BACKEND_REPO` names the repository). `--file <path>` pins a local export. `npm run api:generate` generates `lib/api/generated` from the pin only, and the generated client is committed so API changes show up in review. CI runs `api:verify` (hash check), regenerates the client, fails if it changed, and type-checks it. The current pin was taken from a local export of the uncommitted scaffold, so `backendCommit` is `null`. Re-pin from the first backend CI run on `main`.
- Generator: `@hey-api/openapi-ts` 0.99.0 (MIT), a dev dependency with the fetch client, types, and SDK plugins. The generated code has no runtime dependency. `openapi-typescript` 7.13.0 was considered first, but it declares a peer dependency on TypeScript 5 and this repository uses 6.0.3. `@hey-api/openapi-ts` is pre-1.0, so it is pinned exactly and upgrades need a regenerate and review.
- `@hey-api/openapi-ts` pulled in `cross-spawn` 7.0.6 (critical, GHSA-ghv9-86vm-4v8m, command injection on Windows) and `js-yaml` 4.2.0 (high, quadratic CPU). Both are dev-only, but the critical one affects the Windows machines this is developed on. The frontend `overrides` move them to `cross-spawn` 7.1.2 and `js-yaml` 4.3.2, the patched versions already used elsewhere in the tree. The `npm audit` (including dev dependencies) is clean. Remove the overrides when `@hey-api/openapi-ts` ships the fixes.

**2026-12-02: Dockerfiles and image publishing are added in deliverable 1.**
The owner asked for image build-and-push in each app's CI, which needs Dockerfiles, so they were brought forward from deliverable 18. Deliverable 18 keeps the production hardening.
- Both are multi-stage on `node:22.23.5-alpine3.24`. The build stage runs `npm ci`. The backend also runs `prisma generate`, `nest build`, and `npm prune --omit=dev`, and the frontend runs `next build` with standalone output. The runtime stage holds only production files, runs as the `node` user, and keeps the files owned by root so the app cannot modify itself. `NEXT_TELEMETRY_DISABLED=1` is set in both frontend stages.
- Verified locally: both images build, run as `node`, and answer HTTP 200 (backend `/api/v1/openapi.json`, frontend `/`). The frontend image is 335 MB and the backend 836 MB. `npm prune --omit=dev` keeps the `prisma` CLI and `typescript` in the backend because `@prisma/client` declares them as peer dependencies. That is most of the size, but it also means the same image can run `prisma migrate deploy` for the `migrate` service.
- Still open for deliverable 18: the read-only root filesystem, health checks (`/healthz` does not exist yet), the `migrate` service definition, and slimming the backend image.
- CI: pull requests build the image without pushing, in a job with a read-only token. Pushes to `main` build and push `ghcr.io/<owner>/<repo>:<git-sha>` in a separate job that alone has `packages: write`. The repository name is lowercased, as GHCR requires. Login uses the workflow's `GITHUB_TOKEN` through `docker login --password-stdin`, with no third-party actions. `latest` is never pushed. Image jobs run only after the check, audit, and secret-scan jobs pass. Runs on `main` are never cancelled by newer runs, so every `main` commit gets its image and OpenAPI artifact.

**2026-12-02: Pre-commit secret scanning with lefthook.**
Resolves the open item about a hook manager. `lefthook` 2.2.4 (MIT, Evil Martians, actively maintained) is a dev dependency of both apps. The root repository has no `package.json`, so it uses `npx lefthook@2.2.4 install`. Each repository's `lefthook.yml` runs gitleaks v8.30.1 from the same pinned image as CI, scanning only staged changes (`gitleaks git --pre-commit --staged --redact`). Docker is already required for local development, and this keeps the hook and CI on one version. `pwd -W` and `MSYS_NO_PATHCONV` make the volume path work in Git Bash on Windows.
- Verified on this machine by running the hook command through Git Bash against a throwaway repository. A staged file that matched a temporary custom rule failed with exit 1, and a clean change passed.
- Windows Application Control on the development machine blocks the unsigned `lefthook.exe`, so `lefthook install` itself could not run here. The owner needs to allow it or use another machine. Until then, commits on this machine are not scanned before CI.
- The lefthook npm `postinstall` skips hook installation when `CI` is set. The Dockerfiles set `CI=true` for `npm ci`.

**2026-12-02: SeaweedFS replaces MinIO for local and pilot object storage.**
Approved by the owner. Reason: MinIO is retired as a self-hosted option. The official `minio/minio` repository is gone from Docker Hub, `quay.io/minio/minio` needs authentication, and only third-party repackages remain, so the spec's "pinned MinIO release" could not be met.
- Image: `chrislusf/seaweedfs:4.56`, the official image (standard build, released 2026-11-30). Exact tag, never `latest`. License: Apache-2.0, confirmed from the upstream repository.
- The Compose service is named `s3`, so the stack does not name a vendor. The backend keeps the `S3_*` variable names and talks to it through `@aws-sdk/client-s3` with `forcePathStyle: true`. Swapping to another S3-compatible store needs no code change.
- One `weed server` process runs the master, volume, filer, and S3 gateway, bound to `127.0.0.1:8333` (configurable through `S3_HOST_PORT`).
- Credentials: without any, SeaweedFS allows anonymous access to everything, so `S3_ACCESS_KEY` and `S3_SECRET_KEY` are required in `infra/.env` and passed as `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY`, which SeaweedFS loads as an admin identity. Environment variables show up in process listings, and SeaweedFS prints the access key ID (not the secret) at startup. That is acceptable for local development only. The pilot `s3` service must read its identities from a mounted config file (`-s3.config`), and the backend must use a non-admin identity limited to its bucket. That belongs to deliverable 18.
- Memory: idle use is 68 MiB. Under 40 parallel 2 MiB uploads and reads (400 objects), process memory peaked at 554 MiB, plus up to 456 MiB of reclaimable page cache from writing the volume files. A 512 MiB limit left almost no headroom (anonymous memory reached 472 MiB). The limit is `mem_limit: 1g`, with `GOMEMLIMIT=768MiB` so Go's garbage collector works harder before the kernel would kill the container. The upload and download buffer limits that default to unlimited are capped (`-s3.concurrentUploadLimitMB`, `-filer.concurrentUploadLimitMB`, `-volume.concurrentUploadLimitMB`, and `-volume.concurrentDownloadLimitMB` at 128, `-s3.readerCacheSizeMB` at 64). There were no OOM kills and no restarts in three load runs.
- `-master.volumeSizeLimitMB=1024`, as the SeaweedFS docs recommend for small deployments, instead of the 30 GB default.
- Verified with `@aws-sdk/client-s3` and `@aws-sdk/s3-request-presigner` 3.1183.0, using `forcePathStyle: true` from a throwaway folder outside the repository (no dependency was added):
  - Create a bucket, upload an object, and fetch it with a presigned GET URL (HTTP 200, content matches).
  - The same URL returns 403 `AccessDenied` after its 5-second expiry.
  - After deleting the object, HEAD returns 404. The bucket is then deleted.
  - Unsigned requests and wrong credentials are refused (403, `InvalidAccessKeyId`).
- SeaweedFS logs an STS error at startup ("no signing key found for STS service"). It affects only STS temporary credentials, which the product does not use. Signed S3 requests work.
- `PROJECT_SPEC.md` Sections 3, 5, and 13, `README.md`, and `AGENTS.md` were updated.

**2026-12-02: `effect` is overridden to 3.22.6 in the backend.**
`npm audit --omit=dev` reported three high-severity findings (GHSA-7589-6fvf-x4pw, a ReDoS in `effect` 3.20.0 and below 3.22.1). `effect` reaches the production tree through `@prisma/client`, which declares the `prisma` CLI as a peer, and `@prisma/config` 7.10.1 pins `effect` 3.20.0. Prisma 7.10.1 is the newest stable release, and `npm audit fix --force` would downgrade Prisma to 6.12.0. An npm `overrides` entry moves `effect` to 3.22.6, the same major version. `prisma validate` and `prisma migrate status` still work. Remove the override when a Prisma release ships a patched `effect`.

**2026-12-02: CI on GitHub Actions (`.github/workflows/ci.yml`).** *(Split the same day into one workflow per repository, see "Three git repositories". The pinning and token rules below still apply.)*
Jobs: backend (`prisma validate`, lint, typecheck, unit, e2e, build), frontend (lint, typecheck, unit, build, Playwright on Chromium), dependency audit per app (`npm audit --omit=dev`), and secret scan. Third-party actions are pinned to commit SHAs (`actions/checkout` v7.0.1, `actions/setup-node` v7.2.0). The workflow token is read-only, and checkout does not keep credentials. gitleaks v8.30.1 runs from its official container image against the full git history, because `gitleaks-action` needs a paid license for organization repositories. `NEXT_TELEMETRY_DISABLED=1` is set for the whole workflow. Validated locally with actionlint 1.7.7, and the gitleaks step was run against a copy of the repository with no findings.

**2026-12-02: Local services in `infra/docker-compose.yml`.**
- Postgres `postgres:16.16-bookworm` (Debian, so collation behavior matches glibc hosts) and Redis `redis:7.4.12-alpine`. Exact tags, never `latest`.
- Ports bind to `127.0.0.1` only. This is local development, where the backend runs on the host. Production compose (deliverable 18) publishes no database or Redis ports. Host ports are configurable (`DB_HOST_PORT`, `REDIS_HOST_PORT`) because a local Postgres or Redis may already use the default.
- An init script creates three roles: the container superuser (`postgres`, not used by the app), `tasktracker_owner` (owns the database and schema, runs migrations), and `app_user` (no ownership, no superuser, no `BYPASSRLS`, only data privileges through default privileges). `tasktracker_owner` has `CREATEDB` so `prisma migrate dev` can create its shadow database. That is local only. Verified: `app_user` can read and write a table the owner created, cannot create or alter tables, and is not a superuser.
- Passwords come from `infra/.env` (gitignored), required by Compose's `${VAR:?}` syntax. Redis requires a password. The Redis password appears in the container command line, which is acceptable for local development only.
- Health checks and memory limits on every service. Object storage was added later the same day (see the SeaweedFS entry).

**2026-12-02: `NEXT_TELEMETRY_DISABLED=1`.**
Set in the frontend repo's `.env.example` and in CI. Next.js telemetry is anonymous, but the product does not send usage data to third parties without a decision. The Dockerfiles in deliverable 18 must set it too. Developers can also run `npx next telemetry disable` once per machine.

**2026-12-02: Backend tests on Vitest, compiled by SWC.**
Approved by the owner. Supersedes the earlier "Jest for backend tests" entry. NestJS 12 ships its packages as ESM only, and its CLI now generates Vitest. Under Jest (ESM mode through `--experimental-vm-modules`), unit tests passed but the e2e test failed: Jest's module loader rejects `@nestjs/throttler` (a CommonJS package) requiring the ESM-only `@nestjs/common` ("Cannot require() ES Module ... in a cycle"). Plain Node runs the same code without error. Tests are compiled by SWC through `unplugin-swc` 2.0.0 (MIT) and `@swc/core` 1.16.22 (Apache-2.0, already a dependency of `@nestjs/cli`), with Vite's own transform turned off (`oxc: false`), so the decorator metadata Nest's dependency injection needs comes from one well-known compiler. Unit and e2e tests are two Vitest projects in one config. The e2e suite checks real constructor injection in a controller and that the global throttler returns 429 after the limit. `PROJECT_SPEC.md` Sections 3, 14, and 16 and `AGENTS.md` were updated.

**2026-12-02: PWA uses `@serwist/turbopack` instead of `@serwist/next`.**
Approved by the owner. Next.js 16 builds with Turbopack by default, and `@serwist/next` needs a webpack build (`next build --webpack`). `@serwist/turbopack` is the Serwist project's Turbopack integration and keeps the spec's intent (Serwist, not `next-pwa`). `PROJECT_SPEC.md` Section 3 was updated.

**2026-12-02: Noto Sans Devanagari is the Hindi companion font.**
Approved by the owner. Schibsted Grotesk and Instrument Sans have no Devanagari glyphs, so Hindi text fell back to a system font. Noto Sans Devanagari (SIL Open Font License) is now the second font in both stacks. `DESIGN.md` Section 4 was updated.

**2026-12-02: Scaffold choices where the spec is silent (Phase 1, deliverable 1).**
- Backend is ESM (`"type": "module"`), because NestJS 12 packages are ESM only. Relative imports end in `.js`.
- TypeScript 6.0.3, not 7.0. typescript-eslint supports TypeScript below 6.1, and `@nestjs/swagger` supports 5.x and 6.x.
- Prisma 7.10.1. The npm `latest` tag for `prisma` points to `8.0.0-rc.36`, a release candidate, and the spec asks for stable versions. Prisma 7 needs `prisma.config.ts` and a driver adapter (`@prisma/adapter-pg`). The Prisma CLI reads `MIGRATION_DATABASE_URL` (owner role). The app will use `DATABASE_URL` (`app_user`).
- ESLint 9.39.5 in the frontend, because `eslint-config-next` 16.4.6 depends on plugins that only support ESLint 9. ESLint 9 is past upstream support, so upgrade when `eslint-config-next` allows. ESLint 10.16.0 in the backend.
- Backend lint uses ESLint with typescript-eslint instead of the oxlint setup the Nest CLI generates. This keeps one linter across the repo and supports the custom rule in `PROJECT_SPEC.md` Section 6.3 (no direct Prisma model calls outside repositories).
- Removed the generators' extras that are not in the spec: `@nestjs/observe` (hosted telemetry), `@nestjs/mau` (hosted deployment), Prettier, the sample controller and service, and the Next.js boilerplate assets.
- Kept the Next.js 16 generator defaults `cacheComponents` and `partialPrefetching`. Added `output: "standalone"` per Section 3.
- next-intl runs without locale routing. The locale is fixed to `en` until the signed-in user's locale is wired in. English and Hindi message files exist, and a unit test checks they have the same keys.
- Tailwind default colors, fonts, and text sizes are removed (`--color-*: initial` and so on), so components can only use the `DESIGN.md` tokens.
- The service worker has no runtime caching, so API responses are never cached (Section 11). It is built but not registered yet. Registration, manifest, and icons belong to deliverable 16.
- `@nestjs/throttler` uses its in-memory store for now. The Redis store comes with the auth deliverable.
- Env config is validated with Zod at startup. Only the variables the scaffold uses are required (`NODE_ENV`, `PORT`, `LOG_LEVEL`, `DATABASE_URL`, `REDIS_URL`). Errors name the variables, never their values. In development, `.env` is loaded with Node's built-in `process.loadEnvFile`, so no `dotenv` dependency is needed.
- Each request gets an `X-Request-Id`. A client-supplied ID is reused only if it matches `[A-Za-z0-9._-]{1,128}`. Otherwise a UUID is generated.
- Only packages that deliverable 1 needs are installed. TanStack Query, React Hook Form, Zod (frontend), react-leaflet, Sentry, React Testing Library, `@nestjs/schedule`, the S3 client, Argon2, and otplib are added with the deliverables that use them.
- Each app has `.npmrc` with `save-exact=true`. `engines.node` is `>=22.12.0`.

**2026-12-02: Slide track lives in the frontend repo, `components/slide-track`.**
Approved by the owner. `DESIGN.md` Section 11 put it under `src/components/slide-track` in the frontend, but the repository layout in `PROJECT_SPEC.md` Section 4 has no `src/` folder in the frontend. `DESIGN.md` Section 11 now matches the spec.

**2026-12-02: Middle-dot separators removed from `DESIGN.md`.**
Approved by the owner. Section 8 forbids middle dots, but the layout sketches (Sections 5.1 and 5.2) and the slide-track confirmation text (Section 6) used them. They now use commas ("Tue 2 Dec, Pune Plant 2"). The Section 8 copy examples were updated to match, including the "Checked in" toast.

**2026-12-02: One `.env.example` per app.**
Approved by the owner. The backend repo and the frontend repo each have a `.env.example` at their root that lists their own variable names. The root `.env.example` was removed from `PROJECT_SPEC.md` Section 4, and `README.md` now points to the per-app files. This keeps the two apps independent, as `AGENTS.md` requires.

**2026-12-02: Timestamps on every tenant-scoped model in `PROJECT_SPEC.md` Section 6.2.**
Approved by the owner. `Site`, `Geofence`, `User`, `AttendanceDay`, and `Task` gained `createdAt` and `updatedAt` (`timestamptz`) to match the Section 6.1 convention. `Punch` and `AuditLog` are append-only, so they have `createdAt` only. Section 6.1 now states this exception. `Punch` gained `tenant` and `user` relations, with back-relations `Tenant.punches` and `User.punches` so the schema is valid Prisma.

**2026-12-02: Placeholder `docs/API.md` and `docs/RUNBOOK.md` created.**
Approved by the owner. Both are referenced by the spec and `AGENTS.md`. Each holds a "to be completed in Phase 1" note until the related deliverables are built.

**2026-12-02: The frontend and backend are separate applications.** *(Later the same day each became its own repository, see "Three git repositories".)*
Two separate applications with separate `package.json` files, deployed as separate containers. The frontend talks to the backend only over HTTP. This keeps the mobile apps in Phase 3 free to reuse the API, and avoids a shared-code coupling that is hard to undo later.

**2026-12-02: Frontend is Next.js (App Router) with TypeScript and Tailwind CSS v4.**
Server Components reduce client JavaScript for read-heavy screens, and Next.js gives a clean standalone build for Docker. Tailwind is used with custom design tokens, not a default component kit.

**2026-12-02: Backend is NestJS with TypeScript.**
Modules, guards, and interceptors map directly to the RBAC, tenancy, and audit requirements. Its built-in OpenAPI support generates the contract the frontend and future mobile apps consume.

**2026-12-02: ORM is Prisma with PostgreSQL 16, self-hosted.**
Prisma gives typed queries and committed migrations. The database runs in Docker on the pilot host and later on a private server, so self-hosted Postgres is used instead of the managed Prisma Postgres service. Revisit at Phase 3.

**2026-12-02: Tenant isolation uses Postgres Row-Level Security, set per transaction.**
Prisma does not express RLS in the schema. RLS policies are written in migrations, and `PrismaService.withTenant` sets `app.tenant_id` with `set_config(..., true)` inside each transaction. The application role does not own tables. This gives a database-level guarantee in addition to application filters.

**2026-12-02: Sessions are server-side in Postgres with httpOnly cookies, not JWTs.**
Sessions can be revoked immediately (for example, when an employee is offboarded), which matters for enterprise clients. A JWT could not be revoked before expiry without extra infrastructure.

**2026-12-02: Frontend and backend share one origin through Caddy.**
`/api/*` goes to the backend and everything else goes to the frontend. Cookies are first-party and `SameSite=Lax` works without CORS in production.

**2026-12-02: PWA via Serwist, not next-pwa.**
`next-pwa` is no longer maintained. Serwist is the maintained successor for Next.js service workers.

**2026-12-02: Jest for backend tests, Vitest for frontend tests.** *(Superseded the same day: the backend now uses Vitest, see above.)*
Jest is NestJS's default and needs no setup. Vitest is faster for the React frontend. Both are used with Playwright for end-to-end tests.

**2026-12-02: Visual direction is "Shift Ledger" (see `docs/DESIGN.md`).**
Signal-amber punch track on a cool slate ledger layout, Schibsted Grotesk and Instrument Sans, no cream-and-serif or dark-with-neon defaults. Chosen because the product is used by people on shifts, in bright light, one-handed, and the design should reflect that.

**2026-12-02: Punch control is a slide track, not a tap button.**
Protects against accidental punches from pockets and bags. Keyboard, reduced-motion, and offline states are specified in `DESIGN.md` Section 6.

**2026-12-02: Geolocation is captured only at punch moments in Phase 1.**
Browsers do not support reliable background location in a PWA, and continuous tracking raises privacy obligations under the DPDP Act 2023 that are out of scope for the pilot.

**2026-12-02: Pilot hosting is one Interserver Linux slice, running Docker Compose.**
Chosen for cost and speed. Treated as a pilot, not highly available. Migration to a private server is a configuration change because images and compose files are identical.

## Open

- Outside-geofence default: `FLAG` for pilots.
- Selfie requirement: off by default, per tenant.
- Map tiles: OpenStreetMap for pilot.
- WhatsApp provider: decide in Phase 2.
- Payments: Razorpay or Stripe, decide in Phase 2.
- Native framework (React Native or Capacitor): decide at Phase 3 start.
- Certification target (SOC 2 Type II or ISO 27001): decide at Phase 3 start.
- Repository owner on GitHub (user or organization). It decides the GHCR image path and `BACKEND_REPO`.
- How tenants are created from the admin console (Section 8.10). `app_user` cannot insert tenants, and the policy needs the new tenant's id as the context. Options include an internal-only operator flow that runs the owner-role `createTenant` path as a worker job, or a narrow `SECURITY DEFINER` function. Until then, tenants are created with `npm run tenant:create`. Decide before deliverable 15.

## Pinned Versions

Recorded 2026-12-02 at scaffold time (Phase 1, step 1). The full exact list is in each app's `package.json`, and `package-lock.json` pins transitive dependencies.

- Node.js: 22 LTS (`engines.node >=22.12.0`); container image `node:22.23.5-alpine3.24` (both Dockerfiles)
- TypeScript: 6.0.3 (both apps)
- Next.js: 16.4.6
- React and React DOM: 19.3.1
- Tailwind CSS: 4.3.5 (`@tailwindcss/turbopack` 4.3.5)
- next-intl: 4.16.2
- Serwist: `serwist` 9.6.0, `@serwist/turbopack` 9.6.0, `esbuild` 0.28.2
- Vitest: 5.1.2 (with Vite 8.4.1)
- Playwright: 1.65.2
- ESLint: 9.39.5 with `eslint-config-next` 16.4.6 (frontend); 10.16.0 with `typescript-eslint` 8.74.0 (backend)
- NestJS: `@nestjs/common`, `@nestjs/core`, `@nestjs/platform-express`, `@nestjs/testing` 12.6.3; `@nestjs/cli` 12.0.15
- `@nestjs/swagger`: 12.1.3
- `@nestjs/throttler`: 6.8.0
- `@nestjs/bullmq`: 12.0.2, `bullmq`: 6.7.10
- nestjs-pino: 5.3.2, pino: 10.4.0, pino-http: 11.0.0
- Prisma: `prisma`, `@prisma/client`, `@prisma/adapter-pg` 7.10.1
- Zod: 4.6.7
- class-validator: 0.15.1, class-transformer: 0.5.1
- Backend tests: Vitest 5.1.2 (with Vite 8.4.1), `unplugin-swc` 2.0.0, `@swc/core` 1.16.22, Supertest 7.3.2
- `effect` (override): 3.22.6
- lefthook: 2.2.4 (both apps; `npx lefthook@2.2.4` in the root repository)
- `@hey-api/openapi-ts`: 0.99.0 (frontend)
- Frontend overrides: `cross-spawn` 7.1.2, `js-yaml` 4.3.2
- Noto Sans Devanagari: loaded and self-hosted through `next/font/google`, version managed by Next.js 16.4.6
- PostgreSQL image: `postgres:16.16-bookworm`
- Redis image: `redis:7.4.12-alpine`
- Caddy image: not yet pinned (deliverable 18)
- Object storage image: `chrislusf/seaweedfs:4.56` (SeaweedFS, Apache-2.0)
- CI: `actions/checkout` v7.0.1 (`3d3c42e5aac5ba805825da76410c181273ba90b1`), `actions/setup-node` v7.2.0 (`8fccf151e3ba8038c300f83b40c8fd1e94f9c5ce`), `actions/upload-artifact` v7.0.2 (`cf430e030ddbb5b0abf93d22962f4752f3646cd9`), `ghcr.io/gitleaks/gitleaks:v8.30.1`, `rhysd/actionlint:1.7.12`, runner `ubuntu-24.04`
