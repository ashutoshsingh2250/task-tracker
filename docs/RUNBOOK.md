# Runbook

Deploy, migrations, backup, restore, and incident steps come with deliverable 18 (`PROJECT_SPEC.md` Sections 13 and 14). This file currently covers secrets, account operations (deliverable 4), tenants and roles (deliverable 5), timesheets (deliverable 11), and notifications (deliverable 12).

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
