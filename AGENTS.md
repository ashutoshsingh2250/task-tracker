# AGENTS.md: Working Rules for AI Coding Agents

This is **Task Tracker**, an enterprise attendance and task management platform. It lives in three separate git repositories, cloned side by side (no submodules):

- `task-tracker/` (root repository `task-tracker`): docs, `infra/`, and this file. Its `.gitignore` excludes `task-tracker-frontend/` and `task-tracker-backend/`.
- `task-tracker/task-tracker-frontend/` (repository `task-tracker-frontend`): Next.js (App Router, TypeScript, Tailwind CSS), delivered as a PWA.
- `task-tracker/task-tracker-backend/` (repository `task-tracker-backend`): NestJS (TypeScript) with Prisma ORM on PostgreSQL 16.

Each repository has its own `.gitignore`, `.gitattributes`, `.githooks/pre-commit` (gitleaks pre-commit), and `.github/workflows/ci.yml`. The app repositories have a short `AGENTS.md` that points back here. These rules apply to all three.

Before any work, read only the instructions and documentation relevant to the requested deliverable: follow `AGENTS.md`, inspect the active deliverable row in `docs/PHASES.md`, and read only the relevant `PROJECT_SPEC.md` and `docs/DECISIONS.md` sections. Read `docs/DESIGN.md` only for active frontend/UI work; frontend work is currently deferred by the owner decision below.

## Owner workflow decisions (2026-12-08)

These explicit owner decisions take precedence over the general branch workflow below until the owner changes them:

- **Main-only development.** Make coding and documentation changes directly on `main` in the affected repository. Push completed changes to `origin/main`; consider work shipped only after the main-branch CI is green. Do not create feature branches or PRs for new work under this instruction.
- **Frontend deferral.** Do not start frontend screens or PWA work for any Phase 1 deliverable until deliverable 15 (Admin console) backend completion. Keep those frontend parts open and handle them together afterward. Do not refresh the frontend OpenAPI pin until that deferred frontend batch.

## Agent efficiency and guardrails

- **Token and context budget.** Omit filler and prompt restatements. Read only the relevant sections of `PROJECT_SPEC.md` and `docs/PHASES.md` for the active deliverable; skip `docs/DESIGN.md` while frontend work is deferred. Never read `node_modules/`, build artifacts, lockfiles, or entire directories.
- **Anti-hallucination.** Verify paths, schemas, and library APIs with targeted reads/searches; never guess. If required behavior is missing or ambiguous, state `UNKNOWN` and ask before writing code.
- **Anti-loop circuit breaker.** Never rerun an identical failing command, migration, or edit. Allow at most two distinct fix attempts per failure; if still blocked, stop, state the root cause in one sentence, and offer two alternatives.

## Phase 1 delivery tracking

- `docs/PHASES.md` is the authoritative status and history for every deliverable, including deliverables 1–11. Before starting work, read the requested row and relevant preceding entries; do not infer acceptance from an implementation, merge, or green CI alone.
- Work only on the explicitly requested deliverable/step. Preserve the tracker's accepted/in-progress distinctions and record backend completion separately from any frontend work that remains deferred. Do not copy changing task statuses or implementation histories into these instruction files.
- When work changes a deliverable, update its `docs/PHASES.md` row and the related `docs/API.md`, `docs/RUNBOOK.md`, or `docs/DECISIONS.md` as applicable. `PROJECT_SPEC.md` and `docs/DESIGN.md` remain authoritative and must not be edited to fit an implementation.

## Golden Rules

1. **One phase, one step at a time.** Work only on the step you were asked to do. Phases are in `PROJECT_SPEC.md` Section 14. Do not start the next phase or step without an explicit instruction.
- **Keep the two apps separate.** The frontend repo and the backend repo each have their own `package.json`, tests, Dockerfile, and CI. The frontend talks to the backend only through the HTTP API. Do not import backend source into the frontend or the reverse. The frontend's API client is generated from a pinned copy of the backend's OpenAPI document (frontend repo, `openapi/`), which is updated only with `npm run api:pull`. For cross-repository work, make changes on each repository's `main` in dependency order (backend first); push each repository's completed change and wait for its main CI to pass before considering it shipped.

3. **Spec wins.** If a request conflicts with the spec, stop and ask. If the spec is silent, choose the smallest reasonable option and log it in `docs/DECISIONS.md` with the date and reason.
4. **Server is authoritative.** Time, permissions, geofence evaluation, and attendance status are decided on the backend. Never trust client-supplied validity, roles, or tenant IDs.
5. **Tenant isolation is non-negotiable.** Every tenant-scoped Prisma model has `tenantId` and an RLS policy in a migration. Tenant data is only accessed through `PrismaService.withTenant`. Every new module needs a cross-tenant test.
6. **Every route declares a permission** with `@RequirePermission(...)`, or is explicitly `@Public()`. The route-coverage test must pass.
7. **Audit every state change** in the same transaction as the change. The `audit_logs` table is append-only. Never write update or delete logic for it.
8. **Migrations.** Create with `prisma migrate dev`. Never edit a migration that has been merged. Keep schema changes backward compatible. Never auto-migrate on app startup.
9. **No secrets** in code, logs, fixtures, or chat. Use environment variables and `*_FILE` secrets. If a secret appears in a conversation, flag it so the owner can rotate it. Never print values from `.env`, `.env.*`, or `.secrets/` (no `cat`, `Get-Content`, or `rg` that shows matching lines); print only variable names, for example with `rg -o '^[A-Z_]+=' .env`. To use a value, load it inside the command or script that needs it.
10. **Tests come with features.** Unit tests for rules, integration tests for endpoints, Playwright for user flows. Geo and attendance logic need the most coverage.
11. **Do not add dependencies casually.** Justify any new package in the PR description. Check that it is maintained and that its license is compatible.
12. **Do not silence failures.** Do not disable tests, lint rules, or type checks to make a build pass. Fix the cause or ask.

## Formatting

- No repository has a formatter: Prettier is not installed or configured, and neither lint nor CI checks formatting (proposal in `docs/DECISIONS.md`, "Code formatting: by hand, no formatter").
- Format by hand to match the surrounding code: single quotes, semicolons, two-space indentation, trailing commas in multi-line lists, and long lines (up to about 200 characters) rather than wrapped ones.
- Do not run Prettier or any other formatter on whole files. Its defaults rewrite unrelated lines, and the change then has to be untangled from the diff.

## Frontend Rules

- Read `docs/DESIGN.md` before writing any component or stylesheet. Sections 3, 6, and 9 are the most important.
- Use design tokens (CSS custom properties) only. No hard-coded hex colors in components.
- Do not use shadcn/ui, Material, or any other component kit with its default styling. If you use a primitive library for behavior (for example, Radix), style it fully from the tokens.
- Server Components by default. Add `"use client"` only where interactivity needs it.
- The slide track is a shared component with its own tests. Do not reimplement it per screen.
- All user-facing text comes from `next-intl` message files. English and Hindi keys are both required.
- Keep the copy rules in `DESIGN.md` Section 8: sentence case, active verbs, no apologies in errors, no emoji.
- Service worker is generated by Serwist. Do not use `next-pwa`.

## Backend Rules

- Controllers map HTTP to services. Business logic lives in services. Prisma calls live in repositories.
- DTOs use class-validator with `whitelist` and `forbidNonWhitelisted`.
- Errors are domain exception classes, mapped to RFC 9457 Problem Details by a global filter.
- Geo logic (Haversine, geofence evaluation, flags) lives in the backend repo, `src/geo`, as pure functions with unit tests.
- Background work goes to BullMQ processors in the worker entry point, never inside request handlers.
- Logs use nestjs-pino with a request ID. Never log request bodies that include personal data.
- Env config is validated at startup with Zod. The app refuses to start on invalid config.

## Commands

Update these as the repo evolves. Run them before saying a task is done.

```
# every repository, once per clone (Docker must be running; the hook runs gitleaks from its pinned image)
npm run hooks:install        # app repositories; root repository: git config core.hooksPath .githooks

# backend repo
npm install
npm run start:dev            # API in watch mode
npm run worker:dev           # BullMQ worker
npm run lint
npm run typecheck
npm run test                 # unit (Vitest, SWC transform)
npm run test:e2e             # integration (Vitest and Supertest; Docker Postgres and Redis once modules need them)
npx prisma migrate dev       # local migrations
npx prisma migrate deploy    # production migrations
npx prisma db seed           # deterministic test data
npm run build
npm run openapi:export       # writes openapi.json from the build (CI publishes it as an artifact)

# frontend repo
npm install
npm run dev                  # Next.js dev server on :3000
npm run lint
npm run typecheck
npm run test                 # Vitest
npm run test:e2e             # Playwright (mobile profile for punch flow)
npm run build
npm run api:pull -- --sha <backend commit>   # pin the backend CI artifact (needs gh and BACKEND_REPO)
npm run api:pull -- --file ../task-tracker-backend/openapi.json   # or pin a local export
npm run api:verify           # pinned document matches its recorded hash
npm run api:generate         # regenerate lib/api/generated from the pin

# root repo (infra/)
cp infra/.env.example infra/.env                                     # once; set passwords
docker compose -f infra/docker-compose.yml --env-file infra/.env up -d --wait   # Postgres, Redis, and S3 (SeaweedFS) for local dev
```

## Definition of Done

- Matches the spec, or the deviation is in `docs/DECISIONS.md`.
- Tests pass locally and in CI.
- Permissions, tenant scoping, and audit entries are verified.
- Strings are translated (English and Hindi). Screens match `docs/DESIGN.md`.
- Works at mobile and desktop breakpoints.
- Migrations included and tested on a fresh database.
- `docs/PHASES.md` and, where affected, `docs/API.md` and `docs/RUNBOOK.md` are updated.

## Commits and Branches

- Conventional Commits: `feat:`, `fix:`, `chore:`, `docs:`, `test:`, `refactor:`. Each repository holds one app, so a scope is optional, for example `feat(attendance): ...`.
- **Main-only development:** work directly on `main` and push completed changes to `origin/main`; coding changes must not be done on feature branches or through PRs.
- `main` is always deployable in every repository. Each app's CI pushes an image to GitHub Container Registry tagged with the Git SHA on every `main` commit.
- Do not add the app repositories as submodules of the root repository.

## What Not to Do

- Do not build background GPS tracking. It is out of scope.
- Do not deploy `latest` images or expose Postgres or Redis ports to the host.
- Do not give the application database role table ownership or superuser rights.
- Do not edit `PROJECT_SPEC.md` or `docs/DESIGN.md` to fit an implementation. Propose the change in `docs/DECISIONS.md` and wait for approval.
- Do not generate generic UI. If a screen could belong to any SaaS product, revise it against `DESIGN.md` Section 9.
- Do not use real personal data in fixtures or tests.
