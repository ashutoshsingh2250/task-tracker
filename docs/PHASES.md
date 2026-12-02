# Phase Tracker

Update this file when a deliverable is finished. Full definitions and acceptance criteria are in `PROJECT_SPEC.md` Section 14.

Status values: `Not started`, `In progress`, `Blocked`, `Done`, `Accepted` (owner signed off).

## Phase 1: Foundation and Core Product

| # | Deliverable | Status | Notes |
|---|---|---|---|
| 1 | Repository scaffold (frontend, backend, infra, CI) | Done | 2026-12-02: three repositories on GitHub (root docs and infra, frontend, backend), each with its own CI, lefthook gitleaks hook, `.gitignore`, and `.gitattributes`. `infra/docker-compose.yml` runs Postgres, Redis, and S3 (SeaweedFS). App CI builds Docker images and pushes them to GHCR on `main`; the backend publishes `openapi.json`, and the frontend generates its client from a pinned copy. All checks pass locally, and the latest `main` CI run is green in all three repositories (root `33fd948`, frontend `1e1dc9b`, backend `2d5d7ff`). Follow-up: the OpenAPI copy (frontend repo, `openapi/`) is pinned from a local export; re-pin it from a backend CI artifact with the next backend API change. |
| 2 | Database schema, migrations, RLS | In progress | 2026-12-02: backend repo, `prisma/schema.prisma` has all 30 Phase 1 models. Four migrations: `init`, `row_level_security` (enabled, forced, and a `tenant_isolation` policy on all 29 tables with `tenantId`), `app_user_privileges`, and `tenant_row_level_security` (`tenants` isolated by its own `id`; `app_user` gets SELECT and UPDATE). `scripts/provision-database.sql` creates the owner role, `app_user`, and the database. `npm run tenant:create` creates a tenant with the owner role. Migration tests check RLS on `tenants` and every `tenantId` table, that neither role is a superuser or has BYPASSRLS, `app_user`'s grants, and that `audit_logs` rejects UPDATE, DELETE, and TRUNCATE from `app_user`. Passing locally and on a freshly provisioned cluster. Awaiting owner review and a green CI run. |
| 3 | Tenant context (`withTenant`) and cross-tenant tests | In progress | 2026-12-02: backend repo, `src/prisma/prisma.service.ts` (`PrismaService.withTenant`, interactive transaction with `set_config('app.tenant_id', ..., true)`). Cross-tenant tests for `Punch` and the `tenants` row: tenant B cannot read, update, or write tenant A's rows, and no rows come back without a tenant context, including on a pooled connection that ran `withTenant` before. Later modules add their own cross-tenant tests. Awaiting owner review and a green CI run. |
| 4 | Auth: login, OTP, sessions, rate limits, lockout, MFA, consent | Not started | |
| 5 | RBAC: roles, permissions, route-coverage test | Not started | |
| 6 | Org structure: legal entities, sites, departments, teams | Not started | |
| 7 | Employees: profiles, invitations, CSV import | Not started | |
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
