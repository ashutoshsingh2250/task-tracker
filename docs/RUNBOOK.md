# Runbook

## Pilot and production deployment

Use a clean Linux checkout at `/opt/task-tracker` with Docker Engine, Compose v2 or newer, bash, Python 3, age, rclone and flock. Build on CI only. Record the root commit and the two full image revisions from `infra/docker-compose.prod.yml`. Check all three main workflows before releasing. Authenticate to GHCR with read-only access if necessary.

1. Confirm the host location, owner IP and recovery console access. Test a second key-based SSH session before disabling password and root login. Restrict port 22 to the owner IP, allow TCP 80 and 443, enable fail2ban, automatic security updates and 2 GB swap. Check available memory against the Compose limits and reserve space for backups. Check IPv4 and IPv6 firewall exposure after every change. Only Caddy publishes ports.
2. Point two separate DNS names at the host. Use a dedicated storage origin with no shared cookies. Copy `infra/prod.env.example` to `/etc/task-tracker/prod.env` (0600). Use hostnames without URL schemes and independent random hex passwords of at least 32 bytes each. Configure authenticated SMTP, a VAPID public key and a mailto subject. Never source this file into an interactive shell or print the expanded Compose configuration.
3. Under `CONFIG_DIR/app`, mount single-value files `session` (at least 32 random bytes encoded as hex), `mfa` (32 random bytes encoded as base64), `smtp-user`, `smtp-pass`, `vapid` (matching private key), `access` and `secret` (S3 credentials). Allow read access for container UID 1000 only and protect the parent directory. Escrow the MFA key separately or restored accounts may lose access.
4. Create `CONFIG_DIR/identities.json` for SeaweedFS. Use an `identities` array with named entries, a `credentials` array of `accessKey` and `secretKey` pairs, and `actions`. Use a provisioning identity for bucket creation, a separate app identity with Read, Write and List scoped to tasktracker, and a separate read-only backup identity. No anonymous identity. Ensure the container can read this file. Keep secrets out of Git and logs.

From the checkout run the following in a dedicated deployment shell. Keep these Compose settings for all operations, including cron. The database initialization script creates roles only on an empty volume. Password changes on an existing cluster require corresponding role changes.

```bash
cd /opt/task-tracker
export COMPOSE_FILE="$PWD/infra/docker-compose.prod.yml"
export COMPOSE_ENV_FILES=/etc/task-tracker/prod.env
docker compose --profile operations config --quiet
docker compose --profile operations pull
docker compose up -d --wait db redis s3
docker compose run --rm migrate
docker compose up -d --wait backend worker frontend caddy
docker compose ps
```

Stop at the first failure. Before admitting users, use a path-style rclone S3 remote named `pilot` with the provisioning identity, region us-east-1 and endpoint https://FILES_HOST. Run `rclone mkdir pilot:tasktracker`. Verify unsigned reads fail and signed uploads and downloads work from the app origin. Remove provisioning access after bootstrap. Check HTTPS, the API document at `/api/v1/openapi.json`, service worker at `/serwist/sw.js`, SMTP delivery, and worker processing. A Redis connection alone does not prove job delivery.

For the approved pilot, run `docker compose run --rm migrate npm run tenant:create -- --name "Demo" --slug demo --timezone Asia/Kolkata --admin-email "$DEMO_EMAIL" --admin-name "Demo Admin"` once. Use an approved test inbox. Follow the invitation and configure a site, active geofence, shift and the admin's own assignment. Confirm one-user setup, both languages and the PWA checks below. Keep an evidence log without personal data.

## Verify flexible shifts

Under Admin → Shifts leave Flexible hours unchecked for fixed schedules. For a flexible schedule enter required hours and minutes, set a minimum unpaid break or include the break, and optionally specify a preferred and latest start. Choose working days, save and assign to an active user (including the administrator). Use separate assignments for different teams. Check the effective date and existing assignment conflicts before changing a live schedule.

Verify that 09:35 plus eight hours and a 30-minute unpaid break shows 18:05. Check an early checkout warning, then verify shortage minutes in the attendance register after recomputation. Verify a second fixed employee still sees the usual schedule. Check a nine-hour overnight session, offline replay and approval of a correction on a test tenant before wider use.

## Single-slice pilot

Apply `infra/docker-compose.pilot.yml` after the production file. On the pilot, use `export COMPOSE_FILE=/opt/task-tracker/infra/docker-compose.prod.yml:/opt/task-tracker/infra/docker-compose.pilot.yml` and `export COMPOSE_ENV_FILES=/etc/task-tracker/prod.env` in a privileged shell. The seven long-running limits total 1,360 MiB. Run migrations separately, initially before app startup. Watch swap, OOM kills, disk and queue growth. Size up before using real attendance records if there is memory pressure. Keep temporary DNS and the test tenant for fictional data only.

Use Windows PowerShell `ssh task-tracker-pilot` with the pinned host key and the owner's local SSH identity. Password and root SSH sessions are disabled. The firewall permits SSH from the deployment IP only. If the address changes, use the provider console to add the new trusted IP before removing the previous rule. Keep an independent secure recovery copy of the owner key.

While email is pending, append `:/etc/task-tracker/wait-smtp.yml` to COMPOSE_FILE when recreating the app. This temporary overlay clears both SMTP file settings and uses a reserved invalid host. Do not invite users until SMTP is verified. From PowerShell run `ssh -t task-tracker-pilot sudo /opt/task-tracker/infra/pilot-smtp.py` and enter the SMTP details privately. The helper verifies TLS and authentication before storing credentials, restarts the API and worker, and removes the temporary overlay on success. Return to the two-file configuration. Use the existing provisioning command once with the approved admin address.

### Windows backup destination

The single-slice host runs `task-tracker-backup.timer` at 02:00 Asia/Kolkata with a persistent timer. The service invokes `flock -n /run/lock/task-tracker-backup.lock /bin/bash /opt/task-tracker/infra/pilot-backup.sh`. It needs the age public recipient in `/etc/task-tracker/recipient`, the read-only pilot remote in `/etc/task-tracker/archive.conf` and a root-owned transfer directory `/var/lib/task-tracker-transfer` with group ttadmin and mode 0750. Only complete encrypted bundles are readable by ttadmin. Check `systemctl status task-tracker-backup.service` and `journalctl -u task-tracker-backup.service` after the first scheduled run.

The Windows scheduled task **Task Tracker pilot backup** runs `infra/pull-pilot-backups.ps1` from the owner's Documents/TaskTrackerBackups folder at sign-in and at 02:30, 10:30 and 18:30 local time while signed in. The computer must be online and its IP allowed. It checks SHA-256 before accepting files. Check the latest date after each run. The server prunes complete snapshots by the retention policy. Desktop copies are retained until reviewed manually. Keep a separate offline copy of the decryption identity at `%USERPROFILE%\.ssh\tt_pilot_backup.agekey`. The desktop and server share no private age key.

To recover, use a protected workspace with umask 077. Decrypt the outer bundle with `age -d -i "$AGE_IDENTITY" YYYY-MM-DD.tar.age | tar -xf -`. The extracted mfa file must be protected and restored with the original permissions. Set `ARCHIVE=":local:$PWD/archive"` and follow the isolated restore instructions below with the same age identity. Never extract to a synced or shared folder.

2026-12-27 drill — The first server snapshot reached Windows and was restored into a fresh isolated PostgreSQL volume. Verified 27 migration records and 40 forced-RLS tables. The pilot had no tenant data or stored objects at the time.

## Nightly backups and recovery

Configure root-only rclone remotes. Set `BUCKET=pilot:tasktracker` with a read-only storage credential and `ARCHIVE` to a dedicated, pre-created directory on another provider through an encrypted rclone crypt remote. Escrow its keys and the age private identity offline. Keep only `AGE_RECIPIENT` (the public key) on the host. Store those three environment assignments, the two Compose settings above (absolute paths) and `RCLONE_CONFIG` in a protected environment file for the scheduler. Set host time to site time. Example root crontab for a trusted shell-format file at mode 0600

```cron
0 2 * * * cd /opt/task-tracker && ( set -a && . /etc/task-tracker/backup.env && flock -n /run/lock/task-tracker.lock bash infra/backup.sh )
```

Monitor exit status and the age of the newest complete snapshot. Alert on failure or a gap of 24 hours. Each date contains an age-encrypted custom database dump, a full bucket copy verified by downloading and comparing content, and a completion marker with the dump checksum. Budget for full transfers and storage. Keep the newest snapshots in seven daily, four weekly and three monthly periods. Incomplete directories are excluded from pruning. Investigate before moving a partial directory aside and retrying. Avoid simultaneous uploads during the copy. Back up before each upgrade. Do not reuse a completed date directory.

Monthly, use an isolated clean recovery host with adequate encrypted temporary storage and no live email delivery. Set the same Compose variables, `COMPOSE_PROJECT_NAME=task-tracker-restore`, the original `ARCHIVE`, a fresh empty writable recovery `BUCKET`, and `AGE_IDENTITY` pointing at the offline key file. Export all variables. Use the snapshot's app revisions and MFA key.

```bash
docker compose up -d --wait db redis s3
# Provision the isolated target bucket first. Never point BUCKET at the live remote.
bash infra/restore.sh YYYY-MM-DD
docker compose up -d --wait backend worker frontend
```

Verify migrations, role grants, forced RLS, tenant isolation, object downloads and a test login. Reconcile missing queue work and review audit records before cutover. Do not replay notifications blindly. Record date, snapshot, duration, verification and operator in the drill log. Target recovery within four hours and at most 24 hours of lost data. Unmount the private key and dispose of the isolated environment after review.

**Drill log**

2026-12-27 — Local disposable Compose projects. Verified synthetic data, ownership, grants, forced RLS, retention and rejection of a second restore into a populated target. A separate encrypted drill restored the application schema onto fresh PostgreSQL and SeaweedFS volumes with 27 migrations, 40 forced-RLS tables and one matching test object. Provisioning then created a demo tenant with one user. The archive was local. Full off-host pilot recovery and timing remain open.

## Upgrade, rollback and incidents

Record the prior root revision and image SHAs. Verify a recent recovery point, pull the new pins and run the explicit migration step above before updating app services. Never run migrations on service startup. If migration fails, hold the rollout, inspect migration status and preserve evidence. Do not mark failed migrations resolved without reconciling database state. For an application failure with a compatible schema, check out the prior root release in a clean deployment directory using the same project name, pull and recreate frontend, backend and worker. Never remove live volumes or reverse a migration in place.

For suspected compromise or corruption, restrict ingress, stop affected writes and workers, preserve access logs and audit evidence, notify the owner, rotate affected credentials and revoke exposed sessions. Recover into an isolated target and obtain owner approval before switching traffic. Record impact, downtime, verification and follow-up actions. Keep incident logs free of secret values, signed URLs and request bodies.

## Audit exports

### Initial hook setup (once per clone — Docker required for Gitleaks)
- Root repo: `git config core.hooksPath .githooks`
- App repos (`frontend` / `backend`): `npm run hooks:install`

### Backend (`task-tracker-backend/`)
- Install & dev: `npm install` | `npm run start:dev` (API) | `npm run worker:dev` (BullMQ)
- Quality gates: `npm run lint` | `npm run typecheck` | `npm run test` | `npm run test:e2e` | `npm run build`
- Database & API: `npx prisma migrate dev` | `npx prisma migrate deploy` | `npx prisma db seed` | `npm run openapi:export`

### Frontend (`task-tracker-frontend/`)
- Quality gates: `npm run lint` | `npm run typecheck` | `npm run test` | `npm run build`
- API sync: `npm run api:pull` (run only when the backend contract changes and the owner authorizes the frontend update)

## Creating a tenant

Backend repo, after `npm run build`. Uses `MIGRATION_DATABASE_URL` (the owner role):

```
npm run tenant:create -- --name "<name>" --slug <slug> --timezone <IANA timezone> --admin-email <email> --admin-name "<name>"
```

This creates the tenant, its five system roles, and the first user as an invited Tenant Admin. It queues the invitation through the notification worker. The admin follows the invitation link to set a password. If delivery could not be queued, the command reports that the tenant already exists. Use "Forgot password" from `/t/<slug>/login` to request a reset instead of rerunning the create command.

For a local operator flow, start the backend's isolated provisioning service with `npm run tenant:console`. Set `OPERATOR_KEY_FILE` to a file containing a random 64-character lowercase hexadecimal key. The service also needs the normal `MIGRATION_DATABASE_URL` and `REDIS_URL`; it listens only on `127.0.0.1:4010`. Start the frontend on `127.0.0.1:3000`, open `http://127.0.0.1:3000/operator`, and enter the key. The operator service accepts requests only from that loopback origin and is not mounted in the tenant API. Keep the key private and lock the console when finished.

After the first sign-in, the Tenant Admin sees setup progress on Today and the admin home. The checklist covers a worksite, active attendance geofence, shift, one active user (the Tenant Admin counts), and an active shift assignment that can belong to the admin. Workspace settings remain available from the checklist for branding and policy review.

## System roles and Tenant Admins

- **Backfill or repair:** `npm run roles:sync` (owner role) creates missing system roles and resets drifted permissions to the code definition. Run it after new permission keys are deployed so existing tenants receive them.
- **No Tenant Admin:** the command warns about each tenant without one. Run `npm run roles:sync -- --tenant <slug> --admin-email <email>` to make an existing user the Tenant Admin.
- **Lost the last admin:** the API refuses to remove the last active Tenant Admin. Confirm requests through a channel other than the account.

## Secret files

The backend reads secrets from files named by `*_FILE` variables, never from the variables themselves. Keep secret files out of version control and do not paste values into chat, tickets, or logs. Web Push's `WEB_PUSH_VAPID_PRIVATE_KEY_FILE` follows this rule.

## Timesheets

`timesheets.workLogToleranceMinutes` is a tenant setting, defaults to 30, and accepts 0–480 minutes. A day's logged time exceeding worked time by more than this amount is a warning only; it never blocks submission. Utilization includes approved entries only. See `docs/API.md`, “Timesheets.”

## Reports and exports

Reports use the `report-exports` BullMQ queue. Run both the API and worker for exports and scheduled email; the API records the export durably and enqueues its job. Configure `S3_ENDPOINT`, `S3_BUCKET`, and S3 credentials before expecting a `READY` export. `S3_PUBLIC_ENDPOINT` may be set when signed URLs need a client-visible endpoint. For local browser uploads, set it to `http://127.0.0.1:8333`; Compose allows the localhost frontend origins. The same storage settings enable attendance selfie uploads; a `503 selfie-storage-unavailable` means the API has no complete S3 configuration. Download URLs expire after 15 minutes. The worker claims each scheduled report once per tenant-local date, including during overlapping sweeps.

If Redis is unavailable, queued exports remain durable and can be retried after recovery. Failed exports record only a safe error class. Check `report_exports` and `report_schedules` rows plus worker logs when investigating a failed or delayed report.

## Notifications and Web Push

Email and Web Push notifications are delivered by the backend worker. Start both the API and worker; notification rows are persisted first and the worker retries external delivery with exponential backoff (five attempts). A periodic recovery sweep requeues pending or failed rows if Redis was unavailable during dispatch. The tenant admin can inspect recent failures at `GET /api/v1/notifications/admin/failures` with `settings:write`; the report includes only a safe error class and attempt count. Check worker logs and the SMTP provider/Mailpit before changing user preferences or retrying an event.

Web Push is optional. Configure all three variables or none: `WEB_PUSH_VAPID_PUBLIC_KEY`, `WEB_PUSH_VAPID_PRIVATE_KEY_FILE`, and `WEB_PUSH_VAPID_SUBJECT`. Keep the private key in a secret file, not an environment value. Without the complete configuration, push is disabled while in-app and email remain available. Endpoints returning 404 or 410 are removed automatically; users can register a new subscription from an authenticated client after Push is configured.

## PWA checks

Build the frontend with `npm run build`. In PowerShell set `$env:PWA_PRODUCTION='1'` and `$env:PLAYWRIGHT_PORT='3187'` in a fresh shell, then run `npm run test:e2e -- pwa.spec.ts attendance-offline.spec.ts punch-sync.spec.ts` on an unused port. Check worker control, manifest icons, Chromium installability, offline Today navigation and reconnect. The browser tests use mocked API responses. For a pilot, repeat on HTTPS with a test account and check the attendance register for exactly one record per punch.

If changes are waiting, reconnect and open Today under the original account. Check the server result before retrying. Clearing browser storage removes unsent edits and punches. Close all tabs and installed windows to activate a waiting worker.
