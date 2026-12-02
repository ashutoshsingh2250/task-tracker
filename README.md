# Task Tracker

Enterprise attendance and task management. Geo-tagged check-in and check-out, tasks, leave, timesheets, dashboards, and reports, delivered as a Progressive Web App.

## Stack

- **Frontend:** Next.js (App Router), TypeScript, Tailwind CSS, next-intl, Serwist (PWA)
- **Backend:** NestJS, TypeScript, Prisma ORM, BullMQ, Swagger/OpenAPI
- **Database:** PostgreSQL 16 with Row-Level Security
- **Cache and queues:** Redis 7
- **Storage:** SeaweedFS (S3-compatible), the `s3` Compose service
- **Deployment:** Docker Compose behind Caddy, pilot on an Interserver Linux slice

## Layout

Three separate git repositories, cloned side by side (no submodules). This one is the root repository, and its `.gitignore` excludes `task-tracker-frontend/` and `task-tracker-backend/`.

```
task-tracker/                 repository task-tracker: docs, infra, agent rules
├── task-tracker-frontend/    repository task-tracker-frontend: Next.js app
├── task-tracker-backend/     repository task-tracker-backend: NestJS app and Prisma schema
├── infra/                    Docker Compose, Caddyfile, backup scripts
├── docs/                     Design, decisions, phases, runbook
├── AGENTS.md                 Rules for AI coding agents
└── PROJECT_SPEC.md
```

Each repository has its own CI. The app repositories build a Docker image and push it to GitHub Container Registry, tagged with the Git SHA, on every `main` commit. Backend CI publishes `openapi.json` as an artifact, and the frontend generates its API client from a pinned copy in `task-tracker-frontend/openapi/`.

## Getting Started

Requirements: Node.js 22 LTS, Docker, Docker Compose, git.

```bash
# 0. Clone the three repositories into one folder
git clone https://github.com/ashutoshsingh2250/task-tracker.git
cd task-tracker
git clone https://github.com/ashutoshsingh2250/task-tracker-frontend.git
git clone https://github.com/ashutoshsingh2250/task-tracker-backend.git

# Install the gitleaks pre-commit hook in each repository (Docker must be running when you commit)
npx lefthook@2.2.4 install
(cd task-tracker-frontend && npm install && npx lefthook install)
(cd task-tracker-backend && npm install && npx lefthook install)
```

Each app has its own `.env.example` (`task-tracker-backend/.env.example` and `task-tracker-frontend/.env.example`) listing variable names only. There is no root `.env.example`. The local services read `infra/.env`, created from `infra/.env.example`.

```bash
# 1. Start Postgres, Redis, and S3 object storage (bound to 127.0.0.1 only)
cp infra/.env.example infra/.env   # set the passwords and S3 keys; never commit infra/.env
docker compose -f infra/docker-compose.yml --env-file infra/.env up -d --wait

# 2. Backend
cd task-tracker-backend
cp .env.example .env         # task-tracker-backend/.env.example; fill in values, never commit .env
npm install
npx prisma migrate dev
npx prisma db seed
npm run start:dev

# 3. Frontend (in a second terminal)
cd task-tracker-frontend
cp .env.example .env.local   # task-tracker-frontend/.env.example; never commit .env.local
npm install
npm run dev
```

If Postgres, Redis, or another service already uses port 5432, 6379, or 8333 on your machine, set `DB_HOST_PORT`, `REDIS_HOST_PORT`, or `S3_HOST_PORT` in `infra/.env` and use the same port in `task-tracker-backend/.env`. The S3 endpoint is `http://localhost:8333`, and S3 clients must use path-style requests (`forcePathStyle: true`). Postgres creates the roles only when its volume is first created, so after changing the passwords run `docker compose -f infra/docker-compose.yml down -v` (this deletes local data) and start again.

To run the Playwright tests while another app uses port 3000, set `PLAYWRIGHT_PORT` (for example `3100`).

To update the frontend's API client after a backend change merges, pin that backend commit's CI artifact and regenerate (needs the GitHub CLI): `BACKEND_REPO=<owner>/task-tracker-backend npm run api:pull -- --sha <backend commit>`, then `npm run api:generate`. For local work against an unmerged backend, use `npm run api:pull -- --file ../task-tracker-backend/openapi.json` after `npm run build && npm run openapi:export` in `task-tracker-backend/`.

The app runs at `http://localhost:3000`. The API runs at `http://localhost:4000/api/v1`, with Swagger at `/api/v1/docs`.

## Where to Start Reading

1. `PROJECT_SPEC.md`: what the product does and how it is built.
2. `docs/DESIGN.md`: how it should look and feel.
3. `docs/PHASES.md`: what is done and what is next.
4. `docs/DECISIONS.md`: why things are the way they are.
5. `docs/RUNBOOK.md`: deploy, backup, restore, and incident steps.

## Status

Phase 1 is in progress: the three repositories and the `task-tracker-frontend/` and `task-tracker-backend/` scaffolds exist. See `docs/PHASES.md`.
