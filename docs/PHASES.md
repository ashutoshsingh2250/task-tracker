# Phase Tracker

Update this file when a deliverable is finished. Full definitions and acceptance criteria are in `PROJECT_SPEC.md` Section 14.

Status values: `Not started`, `In progress`, `Blocked`, `Done`, `Accepted` (owner signed off).

## Phase 1: Foundation and Core Product

| # | Deliverable | Status | Notes |
|---|---|---|---|
| 1 | Repository scaffold (frontend, backend, infra, CI) | Accepted | 2026-12-02: three repositories on GitHub (root docs and infra, frontend, backend), each with its own CI, lefthook gitleaks hook, `.gitignore`, and `.gitattributes`. `infra/docker-compose.yml` runs Postgres, Redis, and S3 (SeaweedFS). App CI builds Docker images and pushes them to GHCR on `main`; the backend publishes `openapi.json`, and the frontend generates its client from a pinned copy. All checks pass locally, and the latest `main` CI run is green in all three repositories (root `33fd948`, frontend `1e1dc9b`, backend `2d5d7ff`). Follow-up: the OpenAPI copy (frontend repo, `openapi/`) is pinned from a local export; re-pin it from a backend CI artifact with the next backend API change. |
| 2 | Database schema, migrations, RLS | Accepted | 2026-12-02: backend repo, `prisma/schema.prisma` has all 30 Phase 1 models. Four migrations: `init`, `row_level_security` (enabled, forced, and a `tenant_isolation` policy on all 29 tables with `tenantId`), `app_user_privileges`, and `tenant_row_level_security` (`tenants` isolated by its own `id`; `app_user` gets SELECT and UPDATE). `scripts/provision-database.sql` creates the owner role, `app_user`, and the database. `npm run tenant:create` creates a tenant with the owner role. Migration tests check RLS on `tenants` and every `tenantId` table, that neither role is a superuser or has BYPASSRLS, `app_user`'s grants, and that `audit_logs` rejects UPDATE, DELETE, and TRUNCATE from `app_user`. Passing locally, on a freshly provisioned cluster, and in CI (backend `37a8825`). |
| 3 | Tenant context (`withTenant`) and cross-tenant tests | Accepted | 2026-12-02: backend repo, `src/prisma/prisma.service.ts` (`PrismaService.withTenant`, interactive transaction with `set_config('app.tenant_id', ..., true)`). Cross-tenant tests for `Punch` and the `tenants` row: tenant B cannot read, update, or write tenant A's rows, and no rows come back without a tenant context, including on a pooled connection that ran `withTenant` before. Later modules add their own cross-tenant tests. Green in CI (backend `37a8825`, root `54f6e1c`). |
| 4 | Auth: login, OTP, sessions, rate limits, lockout, MFA, consent | Accepted | 2026-12-02: built in the backend repo. Endpoints under `/api/v1/auth`: `login`, `logout`, `session`, `password-reset/request`, `password-reset/confirm`, `consent`, `mfa/enroll`, `mfa/confirm`, `mfa/verify`. Migration `auth` adds `otp_codes` and `mfa_recovery_codes` (RLS, FORCE, policy, grants) and the `tenant_id_for_slug` `SECURITY DEFINER` function. Global origin (CSRF), throttler (Redis store), and auth guards; `@Public()`. OTP email goes out from the worker through SMTP (Mailpit locally). Locks clear after 30 minutes (per-tenant setting) or with `npm run user:unlock`. 2026-12-03: review fixes applied (one trusted proxy hop, fail closed without Redis, automatic unlock, `__Host-` cookie, extra RLS and function tests); the three proposals were accepted and the spec updated; `docs/API.md` and `docs/RUNBOOK.md` filled in. Final changes: auth routes fail closed and other routes fail open without Redis, `RateLimit-*` headers. Lint, typecheck, 100 unit tests, 111 integration tests, build, and OpenAPI export pass locally. Choices are in `docs/DECISIONS.md`, "Auth choices" and "Review fixes for deliverable 4". 2026-12-03: committed with deliverable 5 (backend `98f5af9`, `8248eaa`; root `9364cae`) and green in CI (backend `57c9cc6`, root `aca714e`). |
| 5 | RBAC: roles, permissions, route-coverage test | Accepted | 2026-12-03: built in the backend repo. `src/rbac/`: permission catalog (Section 7.2 keys as typed constants), five system roles seeded per tenant by `npm run tenant:create` (first user becomes an invited Tenant Admin), backfill with `npm run roles:sync`. Global `PermissionGuard` after the `AuthGuard`, with `@RequirePermission`, `@AnyAuthenticated`, and `@Public`. Unmarked routes are denied at runtime. `ScopeService` checks tenant, legal entity, site, department, team, self, and reporting-line scope for services. Endpoints: `/api/v1/admin` (permissions, roles, role assignments, unlock, MFA reset) and `GET /api/v1/auth/me`. Migrations `rbac_scopes` and `rbac_constraints`: two new scopes, `roles.systemKey`, CHECK constraints, and a unique assignment index. No new tables. Tests cover route coverage, a permission matrix for every system role and route, scope, escalation, last Tenant Admin, revocation on the next request, cross-tenant access, and the backfill. Choices are in `docs/DECISIONS.md`, "RBAC choices". Spec Section 7.3 gained four rules. Follow-ups the same day: MFA reset emails the user a security notice through the worker; spec Sections 6.2 and 7.1 list all seven scopes; owner decisions on the default Employee role and production SMTP are logged. Lint, typecheck, 129 unit tests, 185 integration tests, and build pass locally. Committed (backend `57c9cc6`, root `95ac277`, `66dac7e`, `aca714e`) and green in CI on both. |
| 6 | Org structure: legal entities, sites, departments, teams | Accepted | 2026-12-03: built in the backend repo, `src/org/`. Permission keys `org:read` (Tenant Admin, HR Admin, Site Admin, Manager) and `org:write` (Tenant Admin, HR Admin) added to the catalog and spec Section 7.2; `npm run roles:sync` backfills them. Endpoints under `/api/v1`: `legal-entities`, `sites`, `departments`, `teams` (list with cursor pagination, get, create, update, deactivate) and `GET /org-tree` for the caller's scope. Validation: IANA site timezone, names unique among live siblings, department cycles and depth (5) rejected, team manager must be an active user. Deletion deactivates (`deletedAt`) and is blocked with 409 `org-unit-in-use` listing what blocks it. Scope through `ScopeService`: create, move, and deactivate need tenant scope; department grants now cover sub-departments. Every change is audited with before and after snapshots. Migration `org_structure` (columns, partial unique indexes, CHECK; no new tables). Tests: permission matrix for the 21 new routes, scope (Site Admin, Manager, custom site and entity editors, department and reporting-line visibility), cycles and depth, timezones, each delete guard, cross-tenant isolation for every new endpoint, migration constraints, and route coverage. 2026-12-04 follow-ups: a site's timezone cannot change once punches exist (409 `site-timezone-locked`); concurrent department moves tested against cycles and the depth limit; deliverable 7's self-scoped workplace endpoint logged. Lint, typecheck, 153 unit tests, 257 integration tests, build, and OpenAPI export pass locally. Committed (backend `22a3c3e`, `2bb3633`, `d068206`; root `1d589be`) and green in CI on both. Commits used a manual gitleaks scan because Application Control blocks lefthook on this machine; the full scan of the pushed ranges found no leaks. Choices are in `docs/DECISIONS.md`, "Org structure permission keys", "Org structure choices", "A site's timezone is fixed once punches exist", and "Deliverable 7 adds a self-scoped "my workplace" endpoint". |
| 7 | Employees: profiles, invitations, CSV import | Done | 2026-12-04: built in the backend repo, `src/users/`; not yet committed. Endpoints under `/api/v1/users`: create and invite, get, list (filters, cursor pagination), update, deactivate (with `reassignReportsTo`), reactivate, resend invitation; `directory`, `me/context`, and `PATCH me` for any signed-in user; CSV `import/template`, `import/dry-run`, `import/apply`, and `import/error-report`. No hard delete. New users are `INVITED` with the Employee role at `SELF` in the same transaction (also for `npm run tenant:create`), and get an invitation email from the worker (`user-invitation` queue, ids only in the job) that points to the forgot-password flow. Invitations expire after 7 days; resend is limited to 3 per hour per user. Placement locks live units and the manager `FOR SHARE`; manager changes take a per-tenant reporting-lines lock and reject loops. Deactivation reuses the last-Tenant-Admin check under the tenant lock and revokes sessions and codes. Managers get a limited projection; full profiles need `users:write` reaching the user. Imports are all-or-nothing, with a 30-minute plan tied to the file's SHA-256. Migration `user_admin` adds `users.invitationExpiresAt` and `user_imports` (RLS, FORCE, policy, grants without DELETE). Audit rows redact name, email, and phone. Backend CI gained a Mailpit service for the end-to-end invitation test. Tests: permission matrix and route list for the 14 new routes, scope (Site Admin, Manager projection, filters), default role on every creation path, invitation flow through Mailpit, last admin including a concurrent test (fails with the locks removed), reporting cycles including a concurrent one, the reassign rule, session revocation, self-service escalation, directory fields, CSV edge cases, cross-tenant isolation for every new endpoint, and migration coverage of `user_imports`. Lint, typecheck, 172 unit tests, 323 integration tests, build, and OpenAPI export pass locally. Choices are in `docs/DECISIONS.md`, "User administration choices where the spec is silent (deliverable 7)". Follow-ups (2026-12-04, not yet committed): deactivation also blocks on managed teams (409 `user-manages-teams`, `reassignTeamsTo`, `org:write` per team, raced against team edits); the tenant lock is `FOR NO KEY UPDATE`; the directory lists active users only; apply moves the plan to `APPLIED` under its lock before inserting (concurrent double apply tested); the plan's file hash is cleared on apply and expiry and kept out of audits (migration `user_import_hash_retention` with a CHECK); invitations are bulk queued and sent at concurrency 5 and 10 per second; `rowErrors` and the `/t/[slug]/login` frontend route are documented in `docs/API.md`. Lint, typecheck, 175 unit tests, build, and OpenAPI export pass locally. 332 integration tests pass, in 3 consecutive full runs. Three CPU-heavy tests that hit Vitest's default 5-second timeout under full parallel load now have an explicit 15-second timeout: `lockout` "follows the tenant setting" (22 Argon2id logins), the department depth-limit race, and the Site Admin permission matrix. Every other test keeps the default, and parallelism is unchanged. The delete-guard list was checked against the required blockers and needed no change. |
| 8 | Attendance: geofences, shifts, punch evaluation, regularization, Today screen | Not started | |
| 9 | Tasks: CRUD, statuses, comments, attachments, list and Kanban, recurrence | Not started | |
| 10 | Leave: types, balances, requests, approvals | Not started | |
| 11 | Timesheets (basic) | Not started | |
| 12 | Notifications: in-app, email, Web Push | Not started | |
| 13 | Dashboards and reports with exports | Not started | |
| 14 | Audit log and per-tenant export | Not started | |
| 15 | Admin console | Not started | |
| 16 | PWA: manifest, service worker, offline queue | Not started | Before marking Done, verify the production service worker, installability, and offline punch sync (owner request, 2026-12-02). |
| 17 | Localization: English and Hindi | Not started | |
| 18 | Deployment: production compose, Caddy, backups, RUNBOOK | Not started | |
| 19 | Pilot on Interserver slice | Not started | |

**Phase 1 acceptance:** Not yet reviewed.

## Phase 2: Integrations and Scale

| # | Deliverable | Status | Notes |
|---|---|---|---|
| 1 | SAML 2.0 and OIDC SSO | Not started | |
| 2 | SCIM 2.0 | Not started | |
| 3 | Enforced MFA and IP allow-list | Not started | |
| 4 | Public REST API with keys and scopes | Not started | |
| 5 | Webhooks with signing and replay | Not started | |
| 6 | WhatsApp notifications | Not started | |
| 7 | Report builder and scheduled delivery | Not started | |
| 8 | Shift scheduling and rostering | Not started | |
| 9 | One HRMS or payroll connector | Not started | |
| 10 | Google Calendar and Outlook sync | Not started | |
| 11 | Subscriptions, usage, invoicing | Not started | |
| 12 | Observability upgrade | Not started | |
| 13 | Field-level encryption | Not started | |
| 14 | Penetration test and fixes | Not started | |
| 15 | Retention, legal holds, export and erasure | Not started | |

**Phase 2 acceptance:** Not started.

## Phase 3: Certification and Native Mobile

| # | Deliverable | Status | Notes |
|---|---|---|---|
| 1 | SOC 2 Type II or ISO 27001 | Not started | |
| 2 | Native Android and iOS apps | Not started | |
| 3 | Native background location (where permitted) | Not started | |
| 4 | Device attestation (Play Integrity, App Attest) | Not started | |
| 5 | Native offline sync | Not started | |
| 6 | FCM and APNs push | Not started | |
| 7 | Store submission | Not started | |
| 8 | Production infrastructure and DR | Not started | |
| 9 | Migration to private server | Not started | |
| 10 | Incident response plan and tabletop | Not started | |

**Phase 3 acceptance:** Not started.
