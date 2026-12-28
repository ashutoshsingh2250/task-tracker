# Working Rules for AI Coding Agents (Task Tracker)

## Repositories & Architecture
- **Root (`task-tracker/`):** Docs, `infra/`, and this file (`.gitignore` excludes app repos).
- **Backend (`task-tracker-backend/`):** NestJS (TypeScript), Prisma ORM, PostgreSQL 16, BullMQ.
- **Frontend (`task-tracker-frontend/`):** Next.js (App Router, TypeScript, Tailwind CSS) PWA.
- **Isolation:** Keep apps strictly separate. Frontend communicates only via HTTP API using a pinned OpenAPI spec (`openapi/`, updated only via `npm run api:pull`).

## Owner Workflow Decisions (Active — Overrides General Workflow)
1. **Main-only development:** Work directly on `main` in the affected repo. Push completed changes to `origin/main`; work is shipped only when `main` CI is green. Do not create feature branches or PRs.
2. **Frontend deferral:** Do not build Phase 1 frontend screens or PWA work, and do not refresh the frontend OpenAPI pin, until Deliverable 15 (Admin console) backend is complete.

## Authoritative Docs & State Tracking
- For Phase 1 frontend polish, read [the agent handoff](docs/FRONTEND_HANDOFF.md) before editing. Update its checklist, next action and dated log as each subtask is completed, verified or blocked. Keep deliverable acceptance in `docs/PHASES.md`.
- `docs/PHASES.md` is the authoritative status tracker. Before starting work, read **only** the requested deliverable row and relevant preceding entries—never infer acceptance from code or green CI alone.
- Read only relevant sections of `PROJECT_SPEC.md` and `docs/DECISIONS.md` for the active step. Skip `docs/DESIGN.md` while frontend work is deferred.
- Work **only** on the explicitly requested deliverable/step. Update `docs/PHASES.md` and relevant docs (`API.md`, `RUNBOOK.md`, `DECISIONS.md`) when a deliverable changes. Never edit `PROJECT_SPEC.md` or `docs/DESIGN.md` to fit code.

## Agent Efficiency & Guardrails
- **Token Budget:** Omit filler, greetings, and prompt restatements. Output diffs, commands, or concise bullets only. Never read `node_modules/`, `dist/`, `.next/`, lockfiles, or full directories.
- **Anti-Hallucination:** Spec wins. Never guess file paths, Prisma schemas, or APIs—verify via targeted file read first. If missing or ambiguous, output `UNKNOWN` and ask. If spec is silent, pick the smallest reasonable option and log it in `docs/DECISIONS.md` with date and reason.
- **Anti-Loop Circuit Breaker:** Never run the identical failing command, migration, or edit twice. Allow at most **2 distinct fix attempts** per failure (changing strategy each time). If still blocked, stop, state the root cause in 1 sentence, and propose 2 alternatives.

## Golden Engineering Rules
- **Backend Authority & Security:** Server decides time, permissions, geofence, and attendance. Every tenant-scoped Prisma model must have `tenantId`, RLS policy in a migration, `PrismaService.withTenant` access, and cross-tenant tests.
- **Routes & Auditing:** Every route uses `@RequirePermission(...)` or `@Public()` (route-coverage test must pass). Log every state change to append-only `audit_logs` in the same DB transaction.
- **Migrations & Secrets:** Use `prisma migrate dev` (backward-compatible, never edit merged migrations, no auto-migrate on startup). Never expose secrets or print `.env`/`.secrets/` values (only variable names via `rg -o '^[A-Z_]+=' .env`). Flag exposed secrets immediately.
- **Quality & Dependencies:** Include unit/integration tests with features (strictest on geo/attendance). Never disable tests, lint, or typechecks. Justify new packages in commit messages (check maintenance and license).
- **Formatting:** No formatter is configured. Match surrounding code by hand (single quotes, semicolons, 2-space indent, trailing commas, lines up to ~200 chars). Never run Prettier on whole files.
- **Commit messages:** Do not include `Co-Authored-By` trailers or other co-author attribution naming AI models or assistants (Claude, Codex, Grok, etc.). Before committing, remove any such trailer from the commit message; keep the summary and useful body text.

## Stack Conventions
- **Backend:** Controllers → Services → Repositories. DTOs use `class-validator` (`whitelist`, `forbidNonWhitelisted`). Domain exceptions map to RFC 9457 Problem Details. Pure geo functions live in `src/geo`. Async jobs go to BullMQ workers. Log via `nestjs-pino` (no PII in bodies). Validate env with Zod at startup.
- **Frontend (When Active):** Read `docs/DESIGN.md` (Sections 3, 6, 8, 9) first. Use CSS custom property tokens only (no hard-coded hex, no unstyled component kits). Server Components by default. Reuse shared slide track. All copy in `next-intl` (English + Hindi; sentence case, active verbs, no apologies/emoji). Use Serwist for PWA.
- **Verification:** Run repo lint, typecheck, test, and build commands (see `docs/RUNBOOK.md`) before marking work done.
