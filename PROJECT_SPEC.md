# Task Tracker: Project Specification

> **Audience:** AI coding agents (Cursor, Codex, Claude Code) and developers working in VS Code or Cursor. Read `AGENTS.md`, then this file, then `docs/DESIGN.md` before writing code. Build one phase at a time (Section 14).

Requirement keywords: **MUST** is mandatory for the current phase, **SHOULD** is strongly recommended, **MAY** is optional.

---

## 1. Product

A multi-tenant web application for enterprises to manage:

- Employee attendance with geo-tagged check-in and check-out, geofences, and anomaly flags.
- Tasks with assignment, workflow, deadlines, and audit trails.
- Leave with approval workflows.
- Timesheets, notifications, dashboards, and reports.
- Administration of organizations, sites, roles, policies, and integrations.

Users reach the product as a Progressive Web App (PWA) on desktop, tablet, and mobile. Native Android and iOS apps come in Phase 3 and MUST call the same backend API.

---

## 2. Scope

**In scope (overall):** multi-tenant org hierarchy, SSO and SCIM (Phase 2), geo-tagged attendance, tasks, leave, timesheets, dashboards, exports, audit log, data retention and erasure, public API and webhooks (Phase 2), native apps (Phase 3).

**Non-goals:**

- Continuous background GPS tracking in the PWA. Browsers do not support it reliably. Location is captured only on explicit user actions.
- Payroll calculation. Attendance data is exported for payroll systems.
- Screen, camera, or activity monitoring of employees.
- On-premise client installs (revisit only if a contract requires it).

---

## 3. Technology Stack

| Layer | Choice | Notes |
|---|---|---|
| Language | TypeScript (strict) across frontend and backend | Shared types via a generated OpenAPI client, not a shared package in Phase 1 |
| Frontend framework | **Next.js** (App Router, latest stable at scaffold time) | Built with `output: "standalone"` for Docker |
| Frontend styling | Tailwind CSS v4 with CSS custom property tokens | Design tokens from `docs/DESIGN.md`. No component kit used as-is |
| Frontend data | TanStack Query | Server state. No Redux |
| Forms | React Hook Form with Zod | Zod schemas generated from the API contract where practical |
| i18n | next-intl | English and Hindi in Phase 1 |
| Maps | react-leaflet with OpenStreetMap tiles | Review tile usage policy before production |
| PWA | Serwist (`@serwist/turbopack`) | Turbopack integration for Next.js 16. `next-pwa` is unmaintained; do not use it |
| Frontend tests | Vitest, React Testing Library, Playwright | Playwright runs the punch flow with mocked geolocation on a mobile profile |
| Backend framework | **NestJS** (latest stable at scaffold time) | Modules, guards, interceptors, and pipes |
| Backend ORM | **Prisma ORM** with PostgreSQL | Schema in the backend repo, `prisma/schema.prisma`. Migrations committed |
| Database | PostgreSQL 16, self-hosted in Docker | Row-Level Security (RLS) for tenant isolation |
| Validation | class-validator and class-transformer on DTOs; Zod for env config | |
| API docs | @nestjs/swagger, OpenAPI at `/api/v1/docs` | Used to generate the frontend client |
| Auth | Argon2id password hashing, server-side sessions in Postgres, httpOnly cookies | TOTP MFA with `otplib`. SSO (Phase 2) via `@node-saml/passport-saml` and `openid-client` |
| Rate limiting | @nestjs/throttler with a Redis store | |
| Queues and jobs | Redis 7 with BullMQ (`@nestjs/bullmq`); `@nestjs/schedule` for cron | Worker runs as a separate process from the same backend image |
| Object storage | SeaweedFS for local development and the pilot; S3-compatible via `@aws-sdk/client-s3` (`forcePathStyle: true`) | Attachments, exports, selfies |
| Logging | nestjs-pino (JSON) | Request ID on every log line |
| Backend tests | Vitest with `@nestjs/testing` and Supertest, compiled by SWC (`unplugin-swc`) | Integration tests use Docker Postgres. Vitest is the NestJS 12 default and runs its ESM-only packages natively. SWC emits the decorator metadata Nest's dependency injection needs |
| Error tracking | Sentry (frontend and backend) | |
| Containers | Docker and Docker Compose | Same images for local, pilot, and production |
| Reverse proxy and TLS | Caddy 2 | Routes `/api/*` to backend, everything else to frontend |
| CI | GitHub Actions | Lint, typecheck, test, build images, secret scan, dependency audit |

**Prisma Postgres note:** Prisma also offers a managed database service called Prisma Postgres. This project uses Prisma as the ORM against a self-hosted PostgreSQL 16, because the deployment plan is Docker on Interserver and later a private server. Prisma Postgres MAY be evaluated later and recorded in `docs/DECISIONS.md`.

Pin exact versions of every package at scaffold time, and record the versions and date in `docs/DECISIONS.md`.

---

## 4. Repository Structure

Three separate git repositories, cloned side by side. No submodules.

| Repository | Cloned into | Contents |
|---|---|---|
| `task-tracker` | `task-tracker/` | Docs, `infra/`, agent rules. Its `.gitignore` excludes `task-tracker-frontend/` and `task-tracker-backend/`. |
| `task-tracker-frontend` | `task-tracker/task-tracker-frontend/` | Next.js app |
| `task-tracker-backend` | `task-tracker/task-tracker-backend/` | NestJS app and Prisma schema |

Each repository has its own `.gitignore` (only `.env.example` files are committed), `.gitattributes` (`* text=auto eol=lf`), `.githooks/pre-commit` (gitleaks pre-commit hook, enabled with `core.hooksPath`), and `.github/workflows/ci.yml`. The frontend and backend each have a short `AGENTS.md` that points to `../AGENTS.md` and `../PROJECT_SPEC.md` (and, for the frontend, `../docs/DESIGN.md`).

```
task-tracker/                      # repository: task-tracker
├── AGENTS.md                      # Agent working rules (read first)
├── PROJECT_SPEC.md                # This file
├── README.md                      # Setup and run instructions
├── .github/workflows/ci.yml       # actionlint, Compose validation, secret scan
├── .githooks/pre-commit           # gitleaks on staged changes
├── docs/
│   ├── DESIGN.md                  # Visual direction (read before UI work)
│   ├── DECISIONS.md               # Decision log with date and reason
│   ├── PHASES.md                  # Phase status tracker
│   ├── API.md                     # API reference notes
│   └── RUNBOOK.md                 # Deploy, backup, restore, incident steps
├── task-tracker-frontend/         # repository: task-tracker-frontend
│   ├── AGENTS.md                  # Points to ../AGENTS.md, ../PROJECT_SPEC.md, ../docs/DESIGN.md
│   ├── .github/workflows/ci.yml   # lint, typecheck, test, build, audit, secret scan, image
│   ├── app/                       # App Router routes
│   ├── components/
│   ├── features/                  # attendance, tasks, leave, reports, admin
│   ├── lib/                       # API client, offline queue, geolocation
│   │   └── api/generated/         # Generated from openapi/ (never edited by hand)
│   ├── openapi/                   # Pinned backend OpenAPI document and its source commit
│   ├── messages/                  # en.json, hi.json
│   ├── public/                    # Icons, manifest assets
│   ├── tests/                     # Vitest and Playwright
│   ├── .env.example               # Variable names only, never values
│   ├── Dockerfile
│   └── package.json
├── task-tracker-backend/          # repository: task-tracker-backend
│   ├── AGENTS.md                  # Points to ../AGENTS.md and ../PROJECT_SPEC.md
│   ├── .github/workflows/ci.yml   # lint, typecheck, test, build, OpenAPI artifact, audit, secret scan, image
│   ├── prisma/
│   │   ├── schema.prisma
│   │   ├── migrations/            # Prisma migrations plus custom RLS SQL
│   │   └── seed.ts
│   ├── src/
│   │   ├── main.ts                # HTTP entry point
│   │   ├── worker.ts              # Worker entry point (BullMQ processors)
│   │   ├── app.module.ts
│   │   ├── common/                # Guards, filters, interceptors, decorators
│   │   ├── config/                # Typed, validated env config
│   │   ├── prisma/                # PrismaService and tenant-scoped transactions
│   │   ├── modules/
│   │   │   ├── auth/
│   │   │   ├── tenants/
│   │   │   ├── org/
│   │   │   ├── users/
│   │   │   ├── rbac/
│   │   │   ├── attendance/
│   │   │   ├── tasks/
│   │   │   ├── leave/
│   │   │   ├── timesheets/
│   │   │   ├── notifications/
│   │   │   ├── reports/
│   │   │   ├── audit/
│   │   │   └── integrations/      # Phase 2
│   │   └── geo/                   # Haversine, geofence evaluation (pure functions)
│   ├── test/                      # Integration and e2e specs
│   ├── .env.example               # Variable names only, never values
│   ├── Dockerfile
│   └── package.json
└── infra/
    ├── docker-compose.yml         # Local development
    ├── docker-compose.prod.yml    # Pilot and production
    ├── Caddyfile
    └── scripts/
        ├── backup.sh
        ├── restore.sh
        └── healthcheck.sh
```

**API contract across repositories.** Backend CI exports `openapi.json` from the built app and publishes it as the `openapi-<commit>` artifact. The frontend commits a pinned copy (frontend repo, `openapi/`) together with the backend commit it came from and its SHA-256, and generates its client from that copy only. Frontend CI fails if the copy does not match its hash or the generated client is out of date. A change that spans both apps lands in the backend first, and the frontend then pulls the new pin.

Each backend module contains `*.module.ts`, `*.controller.ts`, `*.service.ts`, `*.repository.ts` (Prisma calls only), `dto/`, and `*.spec.ts`. Modules do not import another module's repository. They call the other module's service.

Each frontend feature folder owns its components, hooks, API calls, and tests. Shared UI lives in `components/`.

---

## 5. Architecture

```
          Browser / PWA (desktop, tablet, mobile)
                       │ HTTPS
                       ▼
                 ┌──────────┐
                 │  Caddy   │  TLS, routing, security headers
                 └────┬─────┘
            /api/*    │    everything else
        ┌─────────────┴──────────────┐
        ▼                            ▼
  ┌───────────┐               ┌────────────┐
  │  backend  │               │  frontend  │
  │  NestJS   │               │  Next.js   │
  │  :4000    │               │  :3000     │
  └──┬──┬──┬──┘               └────────────┘
     │  │  │
     │  │  └──────────┐
     ▼  ▼             ▼
 ┌────────┐      ┌────────┐      ┌──────────┐
 │Postgres│      │ Redis  │◄────►│  worker  │ (same backend image)
 │  16    │      │   7    │      │ BullMQ   │
 └────────┘      └────────┘      └────┬─────┘
                                      ▼
                                 ┌────────┐
                                 │   S3   │ (SeaweedFS for the pilot)
                                 └────────┘
```

### 5.1 Principles

- **Two apps, one contract.** The frontend and backend are separate deployables with separate `package.json` files. The backend's OpenAPI document is the contract. The frontend never imports backend source code.
- **Server is authoritative** for time, permissions, geofence evaluation, and attendance status. Clients submit signals. The server decides.
- **Same origin for the browser.** Caddy serves both apps under one domain, so session cookies are first-party, `SameSite=Lax` works, and no CORS is needed in production.
- **Tenant isolation in Postgres.** Every tenant-scoped table has `tenantId`, and the `tenants` table is isolated by its own `id`. RLS policies enforce it. The application connects as a non-owner role and sets the tenant per transaction (Section 6.3). Application-level filters are a second layer, never the only one.
- **Append-only audit log and punches.** The application role has INSERT and SELECT on `audit_logs` and `punches` only.
- **Background work runs in the worker**, never in request handlers. Anything calling an external service or taking longer than about 500 ms goes to a job.
- **Stateless API containers.** Sessions live in Postgres. The backend can scale out later.
- **Portable deployment.** The same images and compose file run on the pilot host and the later private server. Only environment variables change.

---

## 6. Data Model

### 6.1 Conventions

- Primary keys: `id String @id @default(uuid())` (or UUIDv7 if the team adopts a generator). Stored as `uuid` in Postgres.
- Every tenant-scoped model has `tenantId`, `createdAt`, and `updatedAt`. Exception: append-only models (`Punch`, `AuditLog`) have `createdAt` only, because their rows are never updated.
- Timestamps are `timestamptz`, stored in UTC.
- Soft delete with `deletedAt` where business rules need it. Attendance punches and audit logs are never hard-deleted by the application.
- Enum values are Prisma enums, not free strings.

### 6.2 Core Models (Prisma, abbreviated)

```prisma
model Tenant {
  id        String   @id @default(uuid()) @db.Uuid
  name      String
  slug      String   @unique
  timezone  String   // IANA, default timezone for the tenant
  settings  Json
  status    TenantStatus @default(ACTIVE)
  createdAt DateTime @default(now()) @db.Timestamptz
  updatedAt DateTime @updatedAt @db.Timestamptz
  sites     Site[]
  users     User[]
  punches   Punch[]
}

model Site {
  id        String   @id @default(uuid()) @db.Uuid
  tenantId  String   @db.Uuid
  name      String
  timezone  String
  createdAt DateTime @default(now()) @db.Timestamptz
  updatedAt DateTime @updatedAt @db.Timestamptz
  geofences Geofence[]
  users     User[]
  tenant    Tenant   @relation(fields: [tenantId], references: [id])
  @@index([tenantId])
}

model Geofence {
  id        String   @id @default(uuid()) @db.Uuid
  tenantId  String   @db.Uuid
  siteId    String   @db.Uuid
  name      String
  centerLat Decimal  @db.Decimal(9, 6)
  centerLng Decimal  @db.Decimal(9, 6)
  radiusM   Int      @default(100)
  active    Boolean  @default(true)
  createdAt DateTime @default(now()) @db.Timestamptz
  updatedAt DateTime @updatedAt @db.Timestamptz
  site      Site     @relation(fields: [siteId], references: [id])
  @@index([tenantId, siteId])
}

model User {
  id               String   @id @default(uuid()) @db.Uuid
  tenantId         String   @db.Uuid
  email            String
  phone            String?
  name             String
  employeeCode     String?
  status           UserStatus @default(INVITED)
  locale           String   @default("en")
  timezone         String?
  siteId           String?  @db.Uuid
  managerId        String?  @db.Uuid
  passwordHash     String?
  mfaSecretEnc     Bytes?   // encrypted at the application layer
  consentVersion   String?
  consentAt        DateTime? @db.Timestamptz
  createdAt        DateTime @default(now()) @db.Timestamptz
  updatedAt        DateTime @updatedAt @db.Timestamptz
  site             Site?    @relation(fields: [siteId], references: [id])
  manager          User?    @relation("reporting", fields: [managerId], references: [id])
  reports          User[]   @relation("reporting")
  punches          Punch[]
  @@unique([tenantId, email])
  @@index([tenantId, managerId])
}

model Punch {
  id               String   @id @default(uuid()) @db.Uuid
  tenantId         String   @db.Uuid
  userId           String   @db.Uuid
  type             PunchType          // IN | OUT
  serverTime       DateTime @default(now()) @db.Timestamptz
  clientTime       DateTime?          @db.Timestamptz
  lat              Decimal  @db.Decimal(9, 6)
  lng              Decimal  @db.Decimal(9, 6)
  accuracyM        Float?
  geofenceId       String?  @db.Uuid
  withinGeofence   Boolean
  deviceId         String?
  ip               String?
  userAgent        String?
  status           PunchStatus        // ACCEPTED | FLAGGED | REJECTED
  flags            PunchFlag[]        // LOW_ACCURACY | OUTSIDE_GEOFENCE | CLOCK_SKEW | IMPOSSIBLE_TRAVEL | STATIC_LOCATION | MOCK_SUSPECTED
  idempotencyKey   String?
  source           PunchSource        // WEB | IOS | ANDROID | API | REGULARIZATION
  selfieKey        String?
  createdAt        DateTime @default(now()) @db.Timestamptz   // append-only: no updatedAt
  tenant           Tenant   @relation(fields: [tenantId], references: [id])
  user             User     @relation(fields: [userId], references: [id])
  @@unique([userId, idempotencyKey])
  @@index([tenantId, userId, serverTime])
}

model AttendanceDay {
  id              String   @id @default(uuid()) @db.Uuid
  tenantId        String   @db.Uuid
  userId          String   @db.Uuid
  workDate        DateTime @db.Date      // computed in the site's timezone
  firstIn         DateTime? @db.Timestamptz
  lastOut         DateTime? @db.Timestamptz
  workedMinutes   Int      @default(0)
  lateMinutes     Int      @default(0)
  earlyOutMinutes Int      @default(0)
  overtimeMinutes Int      @default(0)
  status          AttendanceStatus   // PRESENT | ABSENT | LEAVE | HOLIDAY | WEEKOFF | INCOMPLETE | HALF_DAY | REGULARIZATION_PENDING
  computedAt      DateTime @db.Timestamptz
  createdAt       DateTime @default(now()) @db.Timestamptz
  updatedAt       DateTime @updatedAt @db.Timestamptz
  @@unique([userId, workDate])
  @@index([tenantId, workDate])
}

model Task {
  id            String   @id @default(uuid()) @db.Uuid
  tenantId      String   @db.Uuid
  title         String
  description   String?
  statusId      String   @db.Uuid
  priority      TaskPriority       // LOW | MEDIUM | HIGH | URGENT
  assigneeId    String?  @db.Uuid
  creatorId     String   @db.Uuid
  parentId      String?  @db.Uuid
  dueAt         DateTime? @db.Timestamptz
  completedAt   DateTime? @db.Timestamptz
  recurrenceRule String?           // RRULE, nullable
  sortOrder     Float    @default(0)
  deletedAt     DateTime? @db.Timestamptz
  createdAt     DateTime @default(now()) @db.Timestamptz
  updatedAt     DateTime @updatedAt @db.Timestamptz
  @@index([tenantId, assigneeId, dueAt])
}

model AuditLog {
  id          BigInt   @id @default(autoincrement())
  tenantId    String   @db.Uuid
  actorId     String?  @db.Uuid
  actorType   ActorType // USER | SYSTEM | API_KEY
  action      String
  entityType  String
  entityId    String?
  before      Json?
  after       Json?
  ip          String?
  userAgent   String?
  requestId   String?
  createdAt   DateTime @default(now()) @db.Timestamptz   // append-only: no updatedAt
  @@index([tenantId, createdAt])
}

enum RoleScope {
  TENANT        // the whole tenant
  LEGAL_ENTITY  // one legal entity and its sites
  SITE          // one site
  DEPARTMENT    // one department and its teams
  TEAM          // one team
  SELF          // the assignee only
  REPORTS       // the assignee's direct and indirect reports (User.managerId)
}

model Role {
  id          String   @id @default(uuid()) @db.Uuid
  tenantId    String   @db.Uuid
  name        String
  isSystem    Boolean  @default(false)
  systemKey   String?  // TENANT_ADMIN, HR_ADMIN, SITE_ADMIN, MANAGER, EMPLOYEE; set exactly when isSystem
  createdAt   DateTime @default(now()) @db.Timestamptz
  updatedAt   DateTime @updatedAt @db.Timestamptz
  @@unique([tenantId, name])
  @@unique([tenantId, systemKey])
}

model RoleAssignment {
  id        String    @id @default(uuid()) @db.Uuid
  tenantId  String    @db.Uuid
  userId    String    @db.Uuid
  roleId    String    @db.Uuid
  scope     RoleScope
  scopeId   String?   @db.Uuid  // required for LEGAL_ENTITY, SITE, DEPARTMENT, TEAM; null for TENANT, SELF, REPORTS (CHECK)
  createdAt DateTime  @default(now()) @db.Timestamptz
  updatedAt DateTime  @updatedAt @db.Timestamptz
  @@unique([tenantId, userId, roleId, scope, scopeId])  // NULLS NOT DISTINCT in the migration
}
```

Also defined in Phase 1 (fields per Section 8): `LegalEntity`, `Department`, `Team`, `RolePermission`, `Shift`, `ShiftAssignment`, `Holiday`, `RegularizationRequest`, `LeaveType`, `LeaveBalance`, `LeaveRequest`, `TaskStatus`, `TaskComment`, `TaskAttachment`, `TaskWatcher`, `TaskActivity`, `TimeEntry`, `Notification`, `Session`, `PushSubscription`, and, for authentication (Section 8.1), `OtpCode` and `MfaRecoveryCode`.

Every new tenant-scoped table, in any deliverable, gets RLS enabled and forced, the `tenant_isolation` policy, explicit grants to `app_user` in its migration, and coverage in the migration test (Section 6.3).

Enum names are the Prisma enums. Use uppercase snake values.

### 6.3 Tenant Isolation in Prisma and Postgres

Prisma does not express RLS in `schema.prisma`. Implement it with SQL in migrations and a tenant-scoped transaction helper.

**Migration (custom SQL, added to a Prisma migration file):**

```sql
ALTER TABLE "punches" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "punches" FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON "punches"
  USING ("tenantId" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK ("tenantId" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
```

Repeat for every tenant-scoped table. `NULLIF` is required: after a transaction-local setting ends, Postgres leaves it as an empty string on that connection, so a later query without a tenant context would fail on `''::uuid` instead of matching no rows.

**Tenants table:** `tenants` has the same policy on its own key, `"id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid`, enabled and forced. A tenant context sees and updates only its own row. `app_user` has SELECT and UPDATE on `tenants`, and no INSERT or DELETE. Tenants are created with the owner role (backend repo, `npm run tenant:create`), which sets the new tenant's id as the context first. Lookups before the tenant is known (the slug at login, the worker's list of tenants) go through narrow `SECURITY DEFINER` functions, never by relaxing the policy.

**`SECURITY DEFINER` functions:** each one sets a fixed `search_path` (`SET search_path = pg_catalog, public`), returns only the columns its caller needs, has `EXECUTE` revoked from `PUBLIC`, and is granted only to `app_user`. They are created in migrations. Planned:

- Slug to tenant id, for login (deliverable 4).
- A list of active tenant ids for the worker's scheduled jobs (added with the worker work).

A migration test verifies that `tenants` and every table with a `tenantId` column have RLS enabled and forced, with the `tenant_isolation` policy for all roles.

**Roles:** the migration owner (used only by `prisma migrate`) is separate from the application role `app_user`. Neither is a superuser or has `BYPASSRLS`. `app_user` does not own tables, and its table privileges are granted explicitly in migrations, never through default privileges. `audit_logs` and `punches` are append-only for `app_user` (SELECT and INSERT). `FORCE` makes RLS apply even to the owner, but keeping the roles separate is still required. Both roles are created when the database is provisioned (backend repo, `scripts/provision-database.sql`), because they are cluster roles with passwords.

**Request-scoped tenant context:** `PrismaService` exposes `withTenant(tenantId, fn)`, which opens an interactive transaction and runs:

```ts
await tx.$executeRaw`SELECT set_config('app.tenant_id', ${tenantId}, true)`;
```

The `true` argument makes the setting transaction-local, so it cannot leak across pooled connections. Every service method that touches tenant data uses `withTenant`. A lint rule or code review check flags direct `prisma.<model>` calls outside repositories.

**Tests:** for each module, one test creates two tenants, writes data in tenant A, and asserts that tenant B's `withTenant` context cannot read or update it, and that a query without a tenant context returns no rows.

### 6.4 Migration Rules

- Use `prisma migrate dev` locally and `prisma migrate deploy` in production.
- Migrations are reviewed before merge. Merged migrations are never edited.
- Run migrations as a one-off container before the new backend version starts. Never auto-migrate on app startup in production.
- Destructive changes (dropping columns or tables) take two releases: stop writing first, drop later.
- Migrations MUST be backward compatible with the previous backend version to allow rolling deploys.

---

## 7. Roles and Permissions

### 7.1 System Roles (seeded per tenant; copies can be edited)

- **Tenant Admin:** tenant configuration, users, roles, billing, integrations.
- **HR Admin:** employees, shifts, leave policies, attendance corrections, reports.
- **Site Admin:** one site's geofences, attendance, and users.
- **Manager:** own team and reporting lines.
- **Employee:** own punches, tasks, leave, timesheets.

A role is assigned to a user at a scope, which decides whose data its permissions reach. The scopes are:
- `TENANT`: everyone in the tenant.
- `LEGAL_ENTITY`: users at that entity's sites.
- `SITE`: users at that site.
- `DEPARTMENT`: users in that department.
- `TEAM`: users in that team.
- `SELF`: the assignee only.
- `REPORTS`: the assignee's direct and indirect reports, following `User.managerId`.

A user can hold several assignments and reaches the union of their scopes. A broader scope covers a narrower one in the same tree: tenant covers everything, a legal entity covers its sites, and a department covers its teams.

### 7.2 Permission Keys

Format `resource:action`. Examples: `users:read`, `users:write`, `attendance:read`, `attendance:write`, `attendance:approve`, `attendance:export`, `attendance:configure`, `geofences:write`, `tasks:read`, `tasks:write`, `tasks:assign`, `leave:read`, `leave:approve`, `reports:read`, `reports:export`, `roles:manage`, `audit:read`, `settings:write`, `billing:manage`, `org:read`, `org:write`.

### 7.3 Enforcement

- Each controller route declares its permission with a `@RequirePermission('attendance:write')` decorator, enforced by a global guard.
- A test enumerates all registered routes and fails if any route lacks a permission decorator, except routes explicitly marked `@Public()`.
- A route without a permission decorator or `@Public()` is also denied at runtime by the global guard, not only caught by the test.
- Scope checks (the scopes in Section 7.1) run in the service layer on every read and write.
- A manager of Team A cannot read Team B's data, even with a valid session.
- A user cannot grant a permission they do not hold, and cannot assign a role outside their own scope.
- System roles are immutable. Tenants edit copies.
- The last active Tenant Admin cannot be removed or demoted.
- Nobody can approve or reject their own request (regularization, leave, timesheet), even with tenant or site scope. Such a request goes to the next eligible approver.
- `attendance:write` covers only the caller's own punches and regularization requests. The punch endpoint takes the user from the session, never from the request body.
- A minimal directory endpoint (id and display name) for all authenticated users is built in deliverable 7, separate from `users:read`. `users:read` for managers returns a limited projection; HR and admins get full profiles.
- The leave calendar shows availability without leave type or reason, except to the person, their approvers, and HR.
- Hiding a button in the frontend is not enforcement.

---

## 8. Feature Specifications

### 8.1 Authentication and Sessions

**Phase 1**

- Email or phone login with password (Argon2id).
- Users sign in by tenant slug, path-based (for example `/t/acme/login`). A narrow `SECURITY DEFINER` function resolves the slug to a tenant id (Section 6.3).
- Passwords are at least 12 and at most 128 characters, and must not equal the user's email. An unknown account gets the same verification work (a hash against a fixed dummy value) and the same error as a wrong password, so responses do not reveal whether an account exists.
- OTP via email or SMS for first login and password reset.
- OTPs are stored hashed, are single use, expire after 10 minutes, and have an attempt limit per OTP record, in addition to the per-account and per-IP rate limits. Phase 1 sends OTPs by email only. SMS is an interface with no provider until one is chosen.
- Server-side session record in Postgres. Cookie is `HttpOnly`, `Secure`, `SameSite=Lax`, with a random opaque token (only its hash is stored).
- The cookie token has the format `<tenantId>.<random>`, where the random part is 32 bytes from a cryptographically secure generator. Only a hash of the token is stored. The backend reads the tenant id from the token prefix and looks up the session inside `withTenant` for that tenant, so a token edited to name another tenant matches no session.
- State-changing requests (any method except `GET`, `HEAD`, and `OPTIONS`) must have an `Origin` or `Referer` header that matches `APP_BASE_URL`. Requests without a matching header are rejected.
- Idle timeout 30 minutes, absolute timeout 12 hours, both per tenant.
- Concurrent session limit per user (default 5).
- Rate limits: 5 failed attempts per 15 minutes per account and per IP on login and OTP.
- Account lockout after repeated failures, with admin unlock.
- TOTP MFA per user. TOTP secret is encrypted at the application layer. Enforcing MFA per tenant is Phase 2 (Section 10.2).
- MFA includes single-use recovery codes, stored hashed. A session created before MFA verification can call only the MFA verification endpoint until it is verified.
- The Next.js middleware checks cookie presence for route protection only. The backend is the authority for every request.

**Phase 2**

- SAML 2.0 and OIDC SSO per tenant, optional just-in-time provisioning.
- SCIM 2.0 user and group provisioning and deprovisioning. Deprovisioned users lose access within 15 minutes.

### 8.2 Organization Structure

- Tenants define legal entities, sites (each with a timezone and address), departments, and teams.
- Users have one primary site, department, and team, plus an optional reporting manager.
- Hierarchy changes are audited. A site or team with active users or open records cannot be deleted.

### 8.3 Geo-Tagged Attendance (Core Module)

#### 8.3.1 Punch Flow (Frontend)

1. The user drags the slide track to the end (DESIGN.md Section 6). Tapping alone never punches.
2. The client requests the position with `enableHighAccuracy: true`, `timeout: 15000`, `maximumAge: 0`.
3. If permission is denied, the track is disabled and the message explains how to turn location on. Silent failure is not allowed.
4. If the tenant requires a selfie, the client captures it with `getUserMedia`, compresses it, and uploads it with the punch.
5. The client sends `type`, `clientTime` (ISO 8601 with offset), `lat`, `lng`, `accuracyM`, `deviceId`, `idempotencyKey` (client-generated UUID), and optional `selfie`.
6. The client never decides validity.
7. Offline: the punch is stored in IndexedDB with its idempotency key and sent when the connection returns. The UI shows "Saved on this phone. Will sync when you're online."

#### 8.3.2 Server Evaluation (Backend, apply in this order)

1. **Authenticate and authorize.** The user must have `attendance:write` for self.
2. **Idempotency.** If `(userId, idempotencyKey)` exists, return the stored result. No new row.
3. **State check.** Check-in requires no open session. Check-out requires an open check-in. Otherwise return a Problem Details error with a clear message.
4. **Duplicate guard.** Reject a second punch of the same type within 60 seconds (tenant setting).
5. **Geofence evaluation.** Compute the Haversine distance from the user's position to each active geofence at the user's site. `withinGeofence = true` if the distance is at or below `radiusM`. Use the nearest fence for the `geofenceId`.
6. **Accuracy.** If `accuracyM` exceeds the tenant threshold (default 100 m), add flag `LOW_ACCURACY`.
7. **Outside-fence policy** (per tenant or per site):
   - `BLOCK`: reject.
   - `FLAG`: accept with flag `OUTSIDE_GEOFENCE`. Default for pilots.
   - `ALLOW`: accept without flag. For field roles.
8. **Clock skew.** If `|clientTime - serverTime| > 5 minutes`, add flag `CLOCK_SKEW`. `serverTime` is always authoritative.
9. **Impossible travel.** If the speed from the previous punch exceeds 250 km/h (tenant setting), add `IMPOSSIBLE_TRAVEL`.
10. **Static location.** If the last 5 punches share identical coordinates to 6 decimal places, add `STATIC_LOCATION`.
11. **Device signals.** Phase 3 adds `MOCK_SUSPECTED` from device attestation.
12. **Persist** the punch with status `ACCEPTED` (no flags), `FLAGGED` (one or more flags), or `REJECTED`. Write an audit entry in the same transaction.
13. **Enqueue** a job to recompute `AttendanceDay` for the work date.
14. **Notify** the manager if the punch is flagged, per tenant notification settings.

The evaluation logic lives in pure functions in the backend repo, `src/geo`, with unit tests. The service orchestrates them.

#### 8.3.3 Time Rules

- Stored in UTC. Work dates computed in the **site's** timezone.
- A night shift belongs to the work date on which it started.
- Late: first check-in after shift start plus grace minutes.
- Early out: last check-out before shift end.
- Overtime: worked minutes beyond shift length, after any configured threshold.
- Worked minutes exclude break minutes defined by the shift.

#### 8.3.4 Regularization

- Employees request corrections for missed or wrong punches within the regularization window (default 7 days) with a reason.
- Managers approve or reject. Approval creates a new punch with source `REGULARIZATION`. Original punches are kept.
- Every decision is audited.

#### 8.3.5 Manager and Admin Views

- Live status board: who is checked in, at which site, since when.
- Attendance register by date range with filters.
- Flagged queue with approve, reject, and comment actions.
- Map of one user's punches for one day, with geofence overlay.

#### 8.3.6 Privacy and Consent

- A consent screen on first use explains what is collected, when, and why. Consent version and timestamp are stored on the user.
- Location is captured only at punch moments. No background tracking.
- Coordinates are retained per tenant policy (default 24 months), then deleted or anonymized by a scheduled job.
- Employees can export their data and request erasure. Attendance records under a legal retention duty are kept, and the UI states the legal basis.

### 8.4 Tasks

- Create, edit, assign, and archive tasks.
- Tenant-configurable statuses with categories `TODO`, `IN_PROGRESS`, `REVIEW`, `DONE`.
- Priorities: low, medium, high, urgent.
- Subtasks (at least one level).
- Comments with @mentions that create notifications.
- Attachments up to 25 MB, stored in object storage under random keys.
- Recurring tasks from RRULE. A scheduled job creates instances.
- Views: list with sort and filter, Kanban with drag between statuses, calendar.
- Overdue reminder job runs every 15 minutes and sends at most one reminder per task per day.
- Every change writes to `TaskActivity` and `AuditLog`.

### 8.5 Leave

- Tenant-defined leave types with accrual rules (monthly, yearly, on join).
- Balances with an audit trail for manual adjustments.
- Requests with date range and half-day support.
- Approval chain configurable per leave type (manager, optionally HR).
- Overlap check against approved leave and holidays.
- Approved leave sets `AttendanceDay.status = LEAVE` for those dates.
- Team leave calendar.

### 8.6 Timesheets

- Daily time entries against tasks, in minutes, with notes.
- Weekly view with submit and approve.
- Warning when logged time exceeds worked minutes for the day, using a tenant tolerance.
- Utilization report per employee and team.

### 8.7 Notifications

- Channels: in-app and email (Phase 1), Web Push for Android and desktop (Phase 1; iOS only after the app is added to the home screen), WhatsApp Business API via an approved provider (Phase 2).
- Templates are keyed by type and locale, with English and Hindi in Phase 1.
- Users set preferences per channel, except security and compliance notices.
- Delivery through BullMQ with retries and exponential backoff. Failures are visible to admins.

### 8.8 Dashboards and Reports

- Role-based Today screen. Employees see their punch state, due tasks, and leave. Managers see team status and flagged items. Admins see site-level counts.
- Standard reports: attendance register, late and early summary, overtime, leave balances, task completion, overdue tasks, timesheet utilization.
- Exports to CSV, XLSX, and PDF, generated by a worker, stored in object storage, delivered by signed URLs that expire after 15 minutes.
- Scheduled report email in Phase 1 (basic). Full builder in Phase 2.

### 8.9 Audit Log

- Records create, update, delete, login, logout, permission change, export, and punch events.
- Stores actor, action, entity, before and after snapshots (sensitive fields redacted), IP, user agent, and request ID.
- Read requires `audit:read`. The application cannot update or delete rows.
- Per-tenant export.

### 8.10 Admin Console

- Tenant settings: timezone, locale, branding (logo, accent), password and session policy, attendance defaults, regularization window.
- Site and geofence management with a map picker.
- Users: invite, activate, deactivate, reset MFA, unlock.
- Role editor.
- Phase 2: subscription and usage.
- Internal-only system health page (not for tenant admins).

---

## 9. API Conventions

- Base path `/api/v1`. Breaking changes move to `/api/v2`.
- JSON bodies. Responses use `application/json`.
- Plural kebab-case resource names: `/api/v1/attendance-punches`.
- `GET` read, `POST` create or action, `PATCH` partial update, `DELETE` soft delete where applicable.
- Cursor pagination: `?limit=50&cursor=...`. Response includes `nextCursor`.
- Sorting: `?sort=-createdAt`. Filters use documented query names.
- Errors: RFC 9457 Problem Details (`type`, `title`, `status`, `detail`, `instance`, `errors[]` for validation).
- Every request has `X-Request-Id` (generated if missing). It appears in logs and audit rows.
- Retry-prone writes (punches, offline task updates) accept `Idempotency-Key`.
- Timestamps: ISO 8601 with offset in responses. Storage in UTC.
- Rate-limit headers: `RateLimit-Limit`, `RateLimit-Remaining`, `RateLimit-Reset`.
- OpenAPI document at `/api/v1/docs` (UI) and `/api/v1/openapi.json`. CI checks for breaking changes against the last release.
- Health: `GET /healthz` (process alive) and `GET /readyz` (Postgres and Redis reachable).

---

## 10. Security and Compliance

### 10.1 Baseline (Phase 1, MUST)

- HTTPS everywhere, HSTS, TLS 1.2 minimum.
- Security headers. Frontend CSP allows only the app's own scripts. `Permissions-Policy` allows `geolocation` and `camera` for the app origin only.
- Validation on every input. Write DTOs use `whitelist: true` and `forbidNonWhitelisted: true`.
- Prisma parameterizes queries. Raw SQL uses tagged templates (`$queryRaw`), never string concatenation.
- Argon2id for passwords. Never log secrets, tokens, OTPs, or request bodies with personal data.
- Secrets come from environment or Docker secrets (`*_FILE` variables). Secret scanning (gitleaks) runs in CI and pre-commit.
- Dependency audit in CI (`npm audit --omit=dev` for each app) and Dependabot or Renovate enabled.
- Uploads: size and MIME checks server-side, random storage keys, served with `Content-Disposition` and correct `Content-Type`.
- CORS off in production, since the browser uses one origin. Enabled only for local development on a specific origin.
- CSRF: state-changing requests (any method except `GET`, `HEAD`, and `OPTIONS`) must have an `Origin` or `Referer` header matching `APP_BASE_URL` (Section 8.1).
- Cross-tenant tests for every module (Section 6.3).

### 10.2 Enterprise (Phase 2, MUST before large clients)

- SSO (SAML 2.0, OIDC) and SCIM 2.0. Enforced MFA per tenant. Optional IP allow-list.
- Application-level encryption for sensitive columns (MFA secrets, national ID fields if added), with the key from a KMS or Vault.
- Penetration test before first large-client go-live, and at least annually after.
- Data processing agreement template and sub-processor list.

### 10.3 Certification (Phase 3)

- SOC 2 Type II or ISO 27001. Evidence collection starts in Phase 1: change records, access reviews, backup tests, incident log.
- Incident response plan and breach-notification workflow, tested with a tabletop exercise.

### 10.4 India-Specific

- DPDP Act 2023: consent notices, purpose limitation, data minimization, access and erasure workflows, breach readiness, and a grievance contact shown in the app.
- Data residency is a deployment setting, not a code change. Clients who require India-only storage get it through deployment configuration.
- Retention rules support legal holds. Records under hold are never auto-deleted.

*This section states technical requirements. It is not legal advice. Have counsel review the consent flow, retention periods, and privacy notice before launch.*

---

## 11. Frontend Requirements (Next.js PWA)

- **Visual direction:** follow `docs/DESIGN.md` exactly. Do not use a component kit's default look. Tokens are CSS custom properties.
- **Rendering:** Server Components for read-only pages where the data is safe to render on the server. Client Components for interactive pages (punch, Kanban, maps). Data is fetched from the backend with the user's cookie forwarded. Next.js does not hold business logic.
- **Route protection:** middleware checks for the session cookie and redirects to login. Each page still relies on the backend's 401 and 403 responses.
- **Manifest:** name, short name, icons (192, 512, maskable), theme color, `display: standalone`, `start_url: /today`.
- **Service worker (Serwist):** precaches the app shell and static assets. API responses are not cached unless the response is explicitly marked as safe to cache.
- **Offline:** cached Today screen and status. Queued punches and task updates in IndexedDB. Visible offline and pending-sync indicators.
- **Install prompt:** shown after a meaningful action, never on first load.
- **Web Push:** subscription per device, stored by the backend, with an unsubscribe path. On iOS, explain how to add to home screen before asking for notification permission.
- **Breakpoints:** mobile under 640 px, tablet 640 to 1024 px, desktop over 1024 px. The slide track sits within thumb reach on mobile.
- **Accessibility:** WCAG 2.1 AA. Keyboard paths for all desktop flows. Labels on all fields. Focus rings visible.
- **Localization:** `next-intl`. No hard-coded user-facing strings. English and Hindi keys for every string in Phase 1.
- **Performance targets** on a mid-range Android phone over 4G: first contentful paint under 2.5 s, interaction-to-next-paint under 200 ms for the slide track, initial JavaScript under 250 KB gzipped.

---

## 12. Non-Functional Requirements

- **Availability:** pilot target 99% monthly. Production target 99.9% with redundant infrastructure (Phase 3).
- **Recovery:** pilot RPO 24 hours (nightly backups), RTO 4 hours. PITR when production starts (RPO 15 minutes).
- **Performance:** API p95 under 300 ms for standard reads and writes at pilot scale. Reports run as jobs and return a job ID.
- **Scale targets:** 500 concurrent users per tenant, 50 tenants on the pilot host, then scale out.
- **Observability:** structured logs with request IDs, health endpoints, Sentry, and basic metrics (request rate, errors, latency, queue depth, DB connections).
- **Test coverage targets:** 90% for geo logic (backend repo, `src/geo`) and attendance evaluation; 70% overall backend; 70% overall frontend for feature code.

---

## 13. Deployment

### 13.1 Environments

- **Local:** Docker Compose with Postgres, Redis, S3-compatible object storage (SeaweedFS), backend, worker, and frontend in dev mode with hot reload. Local development also runs Mailpit (pinned tag, bound to `127.0.0.1`) to catch OTP and other outgoing email.
- **Pilot:** one Interserver Linux slice running Docker Compose. Not highly available.
- **Production:** private server, same images and compose file, configuration changed through environment variables.

### 13.2 Images

- Multi-stage Dockerfiles for both apps. Build stage installs dev dependencies. Runtime stage contains production dependencies only.
- Frontend runtime uses Next.js standalone output. Backend runtime runs `node dist/main.js`. The worker image runs `node dist/worker.js` from the same backend image.
- Non-root user. Read-only root filesystem where possible.
- Each app repository's CI builds its image on every pull request and pushes it to GitHub Container Registry on every `main` commit: `ghcr.io/<owner>/task-tracker-frontend:<git-sha>` and `ghcr.io/<owner>/task-tracker-backend:<git-sha>`. Images carry the `org.opencontainers.image.source` and `org.opencontainers.image.revision` labels.
- Tags: Git SHA, plus a version tag at release. Never deploy `latest`, and CI never pushes it.
- Base images pinned to exact tags (recorded in `docs/DECISIONS.md`): `node:22-alpine` (currently `node:22.23.5-alpine3.24`), `postgres:16`, `redis:7`, `caddy:2`, `chrislusf/seaweedfs` at a pinned release tag.

### 13.3 Compose Services (production)

| Service | Image | Publishes | Notes |
|---|---|---|---|
| `caddy` | caddy:2 | 80, 443 | Only public entry point |
| `frontend` | `ghcr.io/<owner>/task-tracker-frontend:<git-sha>` | none | Port 3000 internal |
| `backend` | `ghcr.io/<owner>/task-tracker-backend:<git-sha>` | none | Port 4000 internal |
| `worker` | `ghcr.io/<owner>/task-tracker-backend:<git-sha>` | none | `node dist/worker.js` |
| `migrate` | `ghcr.io/<owner>/task-tracker-backend:<git-sha>` | none | One-off, `prisma migrate deploy` |

The production compose file lives in the root repository and names the frontend and backend images by SHA, so a deployment records exactly which commit of each app repository is running.
| `db` | postgres:16 | none | Internal only |
| `redis` | redis:7 | none | Internal only, with a password |
| `s3` | chrislusf/seaweedfs | none | Pilot only. S3 credentials from a mounted config file, not environment variables |

Every service has `restart: unless-stopped`, a health check where applicable, and a memory limit.

### 13.4 Host Hardening (Pilot)

- SSH key-only, root login disabled, fail2ban enabled.
- UFW allows 22 (restricted to the owner's IP), 80, and 443.
- Docker can bypass UFW through its own iptables rules. Bind any internal port to `127.0.0.1`. Verify externally with a port scan after each change.
- Unattended security updates enabled.
- Docker log rotation: `max-size: 10m`, `max-file: 5`.
- 2 GB swap enabled.
- Build images off the production host and push them to a registry, so builds do not starve the live app.

### 13.5 Caddy Routing

- `https://app.example.com/api/*` goes to `backend:4000`.
- Everything else goes to `frontend:3000`.
- Security headers set at Caddy as a second layer.
- JSON access logs with rotation.

### 13.6 Configuration

All configuration comes from environment variables, validated at startup by a Zod schema in the backend repo, `src/config`, and in the frontend repo, `lib/env.ts`. An app refuses to start if a required value is missing or malformed. Startup logs list variable names only, never values.

Backend variables (names only, values in the host environment or Docker secrets):

```
NODE_ENV
APP_BASE_URL                 # https://app.example.com
PORT                         # 4000
DATABASE_URL                 # postgresql://app_user:...@db:5432/tasktracker
MIGRATION_DATABASE_URL       # owner role, used only by the migrate service
REDIS_URL
S3_ENDPOINT
S3_BUCKET
S3_ACCESS_KEY_FILE
S3_SECRET_KEY_FILE
SESSION_SECRET_FILE
MFA_ENCRYPTION_KEY_FILE
LOG_LEVEL
GEO_OUTSIDE_FENCE_DEFAULT    # FLAG | BLOCK | ALLOW
GEO_ACCURACY_THRESHOLD_M     # 100
SMTP_HOST
SMTP_PORT
SMTP_FROM                    # sender address, for example no-reply@example.com
SMTP_USER_FILE
SMTP_PASS_FILE
SENTRY_DSN
```

Frontend variables:

```
NEXT_PUBLIC_APP_NAME
NEXT_PUBLIC_DEFAULT_LOCALE   # en
BACKEND_INTERNAL_URL         # http://backend:4000 (server-side only)
SENTRY_DSN
```

### 13.7 Backups

- Nightly `pg_dump -Fc` at 02:00 site time, encrypted with `age`, uploaded off-host to a different provider from the host (for example, Backblaze B2).
- Object storage bucket (the `s3` service) synced daily with `rclone`, checksums verified.
- Retention: 7 daily, 4 weekly, 3 monthly.
- Monthly restore test on a separate container or host. Results recorded in `docs/RUNBOOK.md`.

---

## 14. Development Phases

Build in order. Each phase has deliverables and acceptance criteria. Do not start a phase until the previous one is accepted by the owner.

### Phase 1: Foundation and Core Product

**Goal:** A secure, multi-tenant PWA where a tenant sets up its organization, employees check in and out inside geofences, and tasks and leave run with audit trails.

**Deliverables**

1. **Repository scaffold.** Three repositories (Section 4): the root repository with docs and `infra/` compose for local development, the frontend repo (Next.js, Tailwind tokens from DESIGN.md, next-intl, Serwist, Vitest, Playwright), and the backend repo (NestJS, Prisma, Vitest, pino, Swagger, throttler, BullMQ). Each has a gitleaks pre-commit hook (`.githooks/pre-commit`) and its own GitHub Actions CI. The app repositories run lint, typecheck, test, build, secret scan, and dependency audit, and build a Docker image that is pushed to GHCR tagged with the Git SHA on `main`. Backend CI publishes `openapi.json` as an artifact, and the frontend generates its API client from a pinned copy.
2. **Database.** Prisma schema for all Phase 1 models in Section 6. Initial migration. RLS migration for every tenant-scoped table. Migration test that checks RLS is enabled and forced. `app_user` role separate from the migration owner.
3. **Tenant context.** `PrismaService.withTenant` and the cross-tenant test suite.
4. **Auth.** Password login, OTP, server-side sessions, rate limits, lockout, TOTP MFA, consent capture.
5. **RBAC.** System roles, permission keys, `@RequirePermission` guard, scoped role assignments, and the route-coverage test.
6. **Org structure.** Legal entities, sites, departments, teams, hierarchy, with delete guards.
7. **Employees.** Profiles, invitations, CSV import with dry-run and an error report.
8. **Attendance.** Geofences, shifts, the punch endpoint with the full evaluation in 8.3.2, `AttendanceDay` recomputation job, regularization workflow, the Today screen slide track, offline queue.
9. **Tasks.** CRUD, statuses, priorities, subtasks, comments with mentions, attachments, list and Kanban views, reminder job, recurring tasks.
10. **Leave.** Types, balances, requests, approvals, overlap checks, attendance integration.
11. **Timesheets (basic).** Daily entries, submit, approve.
12. **Notifications.** In-app and email through BullMQ. Web Push for Android and desktop.
13. **Dashboards and reports.** Role-based Today screen, standard reports, CSV, XLSX, PDF exports through the worker with signed URLs.
14. **Audit log.** Writes in the same transaction as the change, read API, per-tenant export.
15. **Admin console.** Tenant settings, sites and geofence map picker, users, roles, policies.
16. **PWA.** Manifest, service worker, install prompt, offline queue, pending-sync UI.
17. **Localization.** English and Hindi with keys for every string.
18. **Deployment.** Production compose (images by Git SHA from GHCR), Caddyfile, production hardening of the Dockerfiles from deliverable 1 (read-only root filesystem, the `migrate` command), backup and restore scripts, `docs/RUNBOOK.md`.
19. **Pilot.** Deploy to the Interserver slice with a seeded demo tenant.

**Acceptance criteria**

- A tenant can be created and configured (site, geofence, at least 10 users) entirely from the admin console.
- On Android Chrome, an employee checks in and out inside the geofence. Outside it, the punch is flagged or blocked per policy.
- Offline punches sync exactly once (verified by idempotency tests) and show the server time.
- Cross-tenant tests pass for every module. Route-coverage test passes.
- Managers see only their team. Employees see only their own data.
- Every state change appears in the audit log with before and after snapshots.
- Nightly backup runs, is encrypted, lands off-host, and a restore succeeds on a clean host.
- Playwright punch test passes on a mobile profile. Lighthouse PWA installability passes.
- Screens match `docs/DESIGN.md`. A reviewer has checked the list in DESIGN.md Section 9 and found none of the listed defaults.
- `docs/RUNBOOK.md` is complete.

### Phase 2: Integrations and Scale

**Goal:** Enterprise identity, integrations, richer reporting, and operational maturity.

**Deliverables**

1. SAML 2.0 and OIDC SSO per tenant, optional just-in-time provisioning.
2. SCIM 2.0 endpoints with sync logs.
3. Per-tenant enforced MFA and optional IP allow-list.
4. Public REST API with API keys or OAuth client credentials, scopes, rate limits, and published OpenAPI.
5. Webhooks with signed payloads, retries, delivery logs, and a replay tool.
6. WhatsApp notifications through an approved Business API provider, with templates and opt-in tracking.
7. Report builder with saved reports, scheduled delivery, and BI-friendly export.
8. Shift scheduling and rostering, including rotating and night shifts, with overtime rules per site.
9. One HRMS or payroll connector (CSV or REST export), built on the webhook and API layers.
10. Google Calendar and Outlook sync for tasks and leave.
11. Subscriptions, plans, usage metering, and invoicing with PO support. Payment provider: Razorpay or Stripe (decide in DECISIONS.md).
12. Observability upgrade: centralized logs, dashboards, alert routing.
13. Application-level encryption for sensitive columns with keys in a KMS or Vault.
14. Penetration test and fixes.
15. Retention automation, legal holds, data export and erasure workflows.

**Acceptance criteria**

- An Azure AD (Entra ID) or Google Workspace user signs in through SSO. Removing the user in the IdP disables access within 15 minutes.
- Public API has OpenAPI docs, rate limits, and a CI check for breaking changes.
- Webhook consumers verify signatures. Failed deliveries retry and appear in logs.
- Scheduled reports arrive on time in a test tenant.
- High and critical penetration-test findings are fixed and retested.
- A restore test passes, with the time taken recorded.

### Phase 3: Certification and Native Mobile

**Goal:** Compliance certification and native Android and iOS apps that reuse the backend.

**Deliverables**

1. SOC 2 Type II preparation and audit window, or ISO 27001 certification.
2. Native apps for Android and iOS. Framework decided in `docs/DECISIONS.md` (React Native or Capacitor). Shared types come from the OpenAPI client and shared test vectors for geo logic.
3. Native background location for field staff where legally permitted, with clear user controls.
4. Device attestation: Play Integrity (Android) and Apple App Attest (iOS), verified server-side. Feeds `MOCK_SUSPECTED`.
5. Offline sync for native apps with the same conflict rules as the PWA.
6. Push via FCM and APNs.
7. App store submission with privacy labels, data safety forms, and review guideline checks.
8. Production infrastructure: second server or multi-zone setup, managed or replicated Postgres with PITR, S3-compatible storage, tested disaster recovery.
9. Migration from the pilot host to the private server, following the cutover checklist in `docs/RUNBOOK.md`.
10. Incident response and breach-notification plan with a tabletop exercise.

**Acceptance criteria**

- Both apps pass store review.
- Native and PWA produce identical attendance results for the same shared test vectors.
- Attestation failures are logged and flagged, with a per-tenant policy.
- DR test meets the documented RTO and RPO.
- Certification readiness assessment has no critical gaps.

---

## 15. Coding Conventions

- TypeScript strict in both apps. Avoid `any`. Use `unknown` and narrow.
- Backend: business rules in services. Controllers only map HTTP to services. Repositories only call Prisma.
- Frontend: Server Components by default. Add `"use client"` only where interactivity needs it. Data fetching through TanStack Query in client components.
- Dates: `date-fns-tz` or Luxon for timezone math. Never native `Date` for timezone conversion.
- No magic numbers. Thresholds come from typed config or named constants.
- Errors: domain error classes (`PunchOutsideGeofenceError`, `NoOpenSessionError`), mapped to Problem Details by an exception filter.
- Logs: structured. Include request ID. Never include personal data or credentials.
- Commits: Conventional Commits. Branches: `phase1/attendance-punch` style.
- Pull requests pass CI, include tests for new behavior, and update docs when the API or config changes.
- Styling: design tokens only. No hex values in components. No inline styles except computed values.
- Every interactive element is keyboard reachable and labeled.

---

## 16. Testing Strategy

- **Tooling:** Vitest in both apps. The backend compiles tests with SWC so Nest's decorator metadata is emitted, and uses `@nestjs/testing` with Supertest for HTTP tests. Playwright runs end-to-end flows.

- **Unit (backend):** geofence math, time rules, attendance-day computation, permission evaluation, leave balances, RRULE expansion. Highest priority.
- **Integration (backend):** endpoints against real Postgres and Redis from Docker, including RLS and cross-tenant tests.
- **Contract:** the OpenAPI document matches implemented routes. Frontend API client is regenerated and type-checked in CI.
- **Unit (frontend):** slide track threshold, keyboard, and reduced-motion behavior. Offline queue. Formatters.
- **End-to-end (Playwright):** login, admin setup, punch in and out on a mobile profile with mocked geolocation, task creation, leave request and approval, offline punch sync.
- **Security:** cross-tenant attempts, permission matrix, rate limits, secret and dependency scans.
- **Load:** k6 or Artillery against staging before each phase acceptance, to confirm pilot-scale targets.
- **Data:** deterministic seeds in the backend repo, `prisma/seed.ts`. No real personal data in tests.

Geo test vectors live in the backend repo, `src/geo/__tests__`: known coordinate distances, points on the radius boundary, antimeridian crossing, and accuracy edge cases.

---

## 17. Definition of Done

- Matches the spec, or the deviation is recorded in `docs/DECISIONS.md`.
- Unit and integration tests exist and pass in CI.
- Permissions and tenant scoping are enforced and tested.
- Audit entries are written for every state change.
- Strings are translated (English and Hindi).
- Works at mobile and desktop breakpoints.
- Errors use Problem Details, with friendly messages in the UI (following DESIGN.md Section 8).
- Logs contain request IDs and no personal data or secrets.
- Migrations are included and tested on a fresh database and on an upgraded one.
- Docs updated: API notes, RUNBOOK if operations changed, `docs/PHASES.md` status.

---

## 18. Agent Kickoff Prompts

These are the prompts as they were run. Adapt repo names and step numbers, and always append 'Do not commit' for a review step.

**Phase 1, step 1 (scaffold only):**
> Read `AGENTS.md`, `PROJECT_SPEC.md` sections 3, 4, and 14 (Phase 1, deliverable 1), and `docs/DESIGN.md`. Create the Next.js app in the frontend repo and the NestJS app in the backend repo as separate projects with their own `package.json`, with the stack in Section 3. Pin exact versions and record them in `docs/DECISIONS.md`. Add lint, typecheck, and a passing placeholder test to each. Do not implement features. Summarize what you created and the versions you pinned.

**Phase 1, database and tenant isolation:**
> Read `PROJECT_SPEC.md` sections 6 and 7.3. Create the Prisma schema for the models in 6.2, the initial migration, and the RLS migration for every tenant-scoped table. Implement `PrismaService.withTenant`. Write the migration test that asserts RLS is enabled and forced on every tenant table, and the cross-tenant test for the `Punch` model. Do not implement endpoints yet.

**Phase 1, authentication:**
> Read `PROJECT_SPEC.md` sections 7.3, 8.1, 9, and 10.1 and the auth entries in `docs/DECISIONS.md`. Work only in the backend repo, on deliverable 4. Build login by tenant slug (narrow `SECURITY DEFINER` lookup), Argon2id passwords with the documented policy, server-side sessions with `<tenantId>.<random>` tokens (hash stored, `__Host-` cookie when Secure), the Origin/Referer check, OTP through an `OtpSender` interface (email only, Mailpit locally), password reset, lockout with automatic unlock, TOTP MFA with recovery codes, consent capture, a global auth guard with `@Public()`, and audit entries. Auth routes fail closed if Redis is down. Any new table gets RLS, FORCE, the policy, explicit grants, and migration-test coverage. Test for identical errors on unknown versus wrong credentials, lockout, rate limiting with spoofed forwarding headers, session expiry and limits, CSRF, and the MFA gate. Do not commit.

**Phase 1, RBAC:**
> Read `PROJECT_SPEC.md` sections 7, 8.2, and 9. Work only in the backend repo, on deliverable 5. Build the typed permission catalog, per-tenant system roles (seeded by `tenant:create` and a backfill), `@RequirePermission`, `@AnyAuthenticated`, and `@Public` markers enforced by a global guard that denies unmarked routes at runtime, a route-coverage test, one scope resolver for all scopes in Section 7.1, admin endpoints for roles and assignments (plus user unlock and MFA reset), and effective permissions on `/auth/me`. Enforce no escalation, immutable system roles, last-Tenant-Admin protection, and no self-approval. Test the permission matrix, scope isolation, escalation, and that revoked roles take effect on the next request. Do not commit.

**Phase 1, org structure:**
> Read `PROJECT_SPEC.md` sections 6, 7, 8.2, and 9. Work only in the backend repo, on deliverable 6. Add `org:read` and `org:write` to the catalog, then build CRUD for legal entities, sites, departments, and teams with IANA timezone validation, unique names among live siblings, department cycle and depth checks under a lock, a team manager who must be an active user, an org-tree endpoint, and delete guards that deactivate units and return a 409 listing what blocks it (users including invited, child units, geofences, shift assignments, holidays, and live role assignments). Every read and write goes through the scope service, and every change is audited in the same transaction. Test the permission matrix, scope, cycles, each guard, and cross-tenant isolation. Do not commit.

**Phase 1, attendance backend:**
> Read `PROJECT_SPEC.md` section 8.3 fully. Implement the punch endpoint and the evaluation in 8.3.2 in the backend repo, `src/geo` (pure functions) and `src/modules/attendance`. Write unit tests for the geo functions and the evaluation rules first. Then write integration tests for idempotency, state checks, and the outside-fence policy. Do not touch the frontend.

**Phase 1, Today screen and slide track:**
> Read `docs/DESIGN.md` fully, especially Sections 2, 6, and 9, and `PROJECT_SPEC.md` sections 8.3.1 and 11. Plan the Today screen first (one paragraph and an ASCII layout), check it against the Section 9 list, then build it in the frontend repo. Build the slide track as its own component with unit tests for threshold, keyboard, and reduced motion. Use design tokens only.

**Start Phase 2:**
> Phase 1 is accepted. Read `PROJECT_SPEC.md` section 14, Phase 2, and `docs/PHASES.md`. Propose a milestone plan in small reviewable steps, with the order and reasons. Wait for approval before writing code.

---

## 19. Open Decisions

Confirm or change these in `docs/DECISIONS.md` before Phase 1 ends.

1. **Hosting location:** Interserver pilot. Confirm data center location and whether any client needs India-only hosting.
2. **Outside-geofence default:** `FLAG` for pilots, configurable per tenant.
3. **Selfie requirement:** off by default, per-tenant setting. Check legal requirements before enabling.
4. **Languages:** English and Hindi in Phase 1. Marathi and Gujarati in Phase 2.
5. **Map tiles:** OpenStreetMap for pilot. Evaluate a commercial tile provider before enterprise go-live.
6. **WhatsApp provider:** select in Phase 2 (Gupshup, Twilio, or a Meta BSP partner).
7. **Payments:** Razorpay for Indian invoicing, Stripe for international. Decide in Phase 2.
8. **Native framework:** React Native or Capacitor. Decide at Phase 3 start.
9. **Certification:** SOC 2 Type II or ISO 27001. Decide at Phase 3 start based on demand.
10. **Prisma Postgres (managed) vs self-hosted Postgres:** self-hosted in Phase 1. Revisit at Phase 3.
