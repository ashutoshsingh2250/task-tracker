# Runbook

Deploy, migrations, backup, restore, and incident steps come with deliverable 18 (`PROJECT_SPEC.md` Sections 13 and 14). This file currently covers secrets, account operations (deliverable 4), tenants and roles (deliverable 5), and timesheets (deliverable 11).

## Local Setup & Verification Commands

### Initial hook setup (once per clone — Docker required for Gitleaks)
- Root repo: `git config core.hooksPath .githooks`
- App repos (`frontend` / `backend`): `npm run hooks:install`

### Backend (`task-tracker-backend/`)
- Install & dev: `npm install` | `npm run start:dev` (API) | `npm run worker:dev` (BullMQ)
- Quality gates: `npm run lint` | `npm run typecheck` | `npm run test` | `npm run test:e2e` | `npm run build`
- Database & API: `npx prisma migrate dev` | `npx prisma migrate deploy` | `npx prisma db seed` | `npm run openapi:export`

### Frontend (`task-tracker-frontend/`)
- Quality gates: `npm run lint` | `npm run typecheck` | `npm run test` | `npm run build`
- API sync (deferred until deliverable 15 backend completion): `npm run api:pull`

## Creating a tenant

Backend repo, after `npm run build`. Uses `MIGRATION_DATABASE_URL` (the owner role):

```
npm run tenant:create -- --name "<name>" --slug <slug> --timezone <IANA timezone> --admin-email <email> --admin-name "<name>"
```

This creates the tenant, its five system roles, and the first user as an invited Tenant Admin. The admin then opens `/t/<slug>/login`, chooses "Forgot password", and the reset code sets the password and activates the account.

## System roles and Tenant Admins

- **Backfill or repair:** `npm run roles:sync` (owner role) creates any missing system role in every tenant and resets drifted permissions to the code's definition. It also gives every active or invited user without it the Employee role at self scope. Each change is audited as `SYSTEM`. It is safe to run repeatedly. Run it once after deploying deliverable 5 to a database with existing tenants, again after deliverable 8 so HR Admins get `attendance:configure`, and after deliverable 11 so existing tenants receive `timesheets:read` and `timesheets:approve`.
- **No Tenant Admin:** the command warns about each tenant without one. Run `npm run roles:sync -- --tenant <slug> --admin-email <email>` to make an existing user the Tenant Admin.
- **Lost the last admin:** the API refuses to remove the last active Tenant Admin. If the account is unusable (left the company, lost MFA), use the command above for another user. Confirm the request through a channel other than the account.

## Secret files

The backend reads secrets from files named by `*_FILE` variables, never from the variables themselves. The app refuses to start if a file is missing or the wrong size, and the error names the variable, not the value. Generate each value once per environment, and never paste it into chat, tickets, or logs.

| Variable | Content | Generate |
|---|---|---|
| `SESSION_SECRET_FILE` | at least 32 random bytes | `openssl rand -base64 48 > session_secret` |
| `MFA_ENCRYPTION_KEY_FILE` | exactly 32 bytes, base64 | `openssl rand -base64 32 > mfa_encryption_key` |

- **Locally**, keep them in the backend repo's `.secrets/` folder (ignored by git and Docker) and point `.env` at them, for example `SESSION_SECRET_FILE=.secrets/session_secret`. In production they are Docker secrets.
- **The session secret** keys the hashes of session tokens, OTPs, recovery codes, and rate-limit keys. Changing it signs everyone out and voids open reset codes and all recovery codes. Users with MFA keep their authenticator but need new recovery codes.
- **The MFA key** encrypts TOTP secrets. Losing or changing it makes every enrolled authenticator unusable until MFA is reset for those users. Back it up with the database backups, but store it separately.

## Unlocking an account

An account locks after 10 consecutive failed password or MFA checks. All its sessions end, and an `auth.lockout` audit row is written. The lock clears on its own 30 minutes after it was set. The next login attempt after that unlocks it with an `auth.account_unlocked` row (actor `SYSTEM`, `source: auto-unlock`). A tenant can change the delay with `settings.lockout.autoUnlockMinutes` (0 to 1440). 0 means only a manual unlock clears it.

To unlock now (backend repo, after `npm run build`; uses `DATABASE_URL`):

```
npm run user:unlock -- --tenant <slug> --email <email>
```

- **Exit codes:** 0 means unlocked or not locked. 1 means a configuration error, or no such user in an active tenant. 2 means bad arguments.
- **Effect:** the command clears the lock and the failure count, and writes `auth.account_unlocked` with `source: cli`.
- **Admin endpoint:** `POST /api/v1/admin/users/<id>/unlock`, for users with `users:write` reaching that user (`source: admin`).
- **Before unlocking at a user's request,** confirm who is asking through a channel other than the account itself. A lockout may mean someone else is guessing.

A password reset does not clear a lock.

## Resetting MFA

A user who lost their authenticator and recovery codes needs an MFA reset: `POST /api/v1/admin/users/<id>/mfa-reset`, by someone with `users:write` reaching them. It turns MFA off, deletes recovery codes, and signs the user out everywhere, and the user enrolls again after signing in. The worker emails the user a notice. If Redis is down when the reset happens, the reset still applies, but the notice is not sent: the API logs `MFA reset notice for user <id> not queued`, so tell the user directly. Confirm the person's identity outside the account first: this removes the second factor.

## Invitations and deactivated users

- **Invitations:** a new user is `INVITED` and gets an email from the worker (`user-invitation` queue) with the tenant's sign-in link and steps for "Forgot password". The worker must be running for it to go out. The invitation expires after 7 days. After that, a reset request sends no code. An administrator resends it with `POST /api/v1/users/<id>/invitation`, at most 3 times per hour per user, and each resend gives 7 more days.
- **If the email did not go out:** when Redis is down at creation, the user is still created and the API logs `Invitation for user <id> not queued`. Resend once Redis is back. Check Mailpit locally, or the provider's logs in production, before resending repeatedly.
- **Large imports:** a 1000-row import queues 1000 invitations at once. The worker sends at most 5 at a time and 10 per second, so the last one goes out about 2 minutes later. A queue that keeps growing means the worker is down or the SMTP relay is failing; check the worker logs before resending.
- **Deactivation** signs the user out everywhere and cancels unused codes. It is refused for the last active Tenant Admin, for yourself, while the user still has active or invited direct reports unless `reassignReportsTo` names who takes them over, and while the user manages a live team unless `reassignTeamsTo` names the new manager. The refusal lists the teams. Reassigning teams needs `org:write` for them, so a Site Admin asks an HR Admin or Tenant Admin. **Reactivation** puts the user back to `ACTIVE`, or to `INVITED` with a new invitation if they never set a password. Fix a placement on a deactivated site, team, department, or manager first. Attendance stops counting on the deactivation date and counts again from the reactivation date (or from accepting the new invitation), so the gap gets no absences. Each active span is a row in `user_active_periods`, so every earlier gap stays excluded too, however often a user is deactivated and reactivated.

## Attendance configuration

- **Defaults:** `GEO_OUTSIDE_FENCE_DEFAULT` (`BLOCK`, `FLAG`, or `ALLOW`; default `FLAG`) and `GEO_ACCURACY_THRESHOLD_M` (5 to 1000; default 100) are the base for every tenant. The API refuses to start with any other value. A tenant's own values (`PATCH /attendance-policy`) and a site's override replace them. Changing an env value changes every tenant that has not set its own.
- **A site with no active geofence under `BLOCK`:** the API refuses to deactivate the last active geofence while the site's effective policy is `BLOCK`, but it lets an admin set `BLOCK` on a site with no geofences. Every punch there will be rejected (deliverable 8b). If employees at a site report that every punch is refused, check `GET /sites/:siteId/geofences` and `GET /sites/:siteId/attendance-policy` first.
- **Punches refused with 403 `consent-required`:** the user has not accepted location capture (`POST /auth/consent`). There is no admin override; the user must consent.
- **Shift edits and history:** each stored attendance day keeps the shift timing it was first computed with (`attendance_days.shift*` columns). Editing a shift or an assignment changes days computed after the edit, not days already stored.
- **A shift can't be deactivated:** the 409 `shift-in-use` counts live and future assignments, including those of deactivated users. Delete the ones that have not started, and end the started ones with `effectiveTo` (today at the earliest; past dates can't change). An assignment ending today still counts until the day is over in the user's timezone, so the shift can be deactivated the next day.

## Selfie storage

Selfies go to S3-compatible storage (SeaweedFS locally, the `s3` service in `infra/docker-compose.yml`). The backend needs all four of `S3_ENDPOINT`, `S3_BUCKET`, `S3_ACCESS_KEY_FILE`, and `S3_SECRET_KEY_FILE`, or none; it refuses to start with only some. `S3_REGION` defaults to `us-east-1`. `S3_PUBLIC_ENDPOINT` is the address devices upload to, when it differs from the one the API reaches (for example `http://127.0.0.1:8333` for a browser on the host while the API uses `http://s3:8333`).

- **Without storage,** `POST /attendance/selfie-uploads` and any punch carrying a `selfieKey` return 503 `selfie-storage-unavailable`. Punches without a selfie still work, so leave `selfieRequired` off until storage is set up.
- **The bucket** is not created by the API. Create it once per environment, for example `aws --endpoint-url http://127.0.0.1:8333 s3 mb s3://<bucket>` with the key pair from `infra/.env`. Keep it private: devices upload through presigned URLs only (5 minutes, JPEG, at most 2 MB, under `tenants/<tenantId>/selfies/<userId>/`).
- **Credentials** are files, like the other secrets. Use a key pair limited to the bucket in production.
- **Never make the bucket or an object public.** Viewing a selfie will be through a short-lived signed URL after a permission check (a later step). Selfies are kept until the Phase 2 retention job deletes them; do not delete them by hand.

## Integration test database

The backend's integration tests create a fresh database per run and drop it with `DROP DATABASE ... WITH (FORCE)`. That needs `tasktracker_owner` to have `CREATEDB` and membership in `pg_signal_backend`. CI and a new `infra` volume grant both. On a local volume created before 2026-12-05, run once as the Postgres superuser: `GRANT pg_signal_backend TO tasktracker_owner;` (for example by piping it into `docker exec -i task-tracker-db-1 sh -c 'psql -U "$POSTGRES_USER" -d postgres'`). Never grant either in production.

## Attendance day recompute

Each punch queues a recompute of its day (`attendance-recompute` queue), and the worker stores the result in `attendance_days` with an `attendance_day.computed` audit row (actor `SYSTEM`). The punch response already shows the day as computed at that moment.

- **When Redis is down,** punches still save and answer. The API waits at most 2 seconds for the queue, then logs `Could not queue the attendance recompute for punch <id>` as a warning. Nothing needs replaying by hand.
- **The sweep** runs in the worker every 5 minutes, tenant by tenant. It works through stored recompute requests, recomputes days in the last 7 days whose stored punch count differs from the punches recorded, records absences, and finalizes old days. After an outage, stored days catch up within 5 minutes of Redis and the worker being back. An outage longer than 7 days leaves older punch days unstored; there is no manual recompute command yet.
- **Recompute requests:** a holiday or shift assignment change stores rows in `attendance_recompute_requests` with the change, and the API queues a `drain` job (or logs `Could not queue the attendance recompute drain for tenant <id>` while Redis is down; the sweep picks the rows up anyway). Rows disappear once done. Rows that stay for more than a few sweeps mean the worker is down or failing on them.
- **Absences:** the sweep stores `ABSENT`, `LEAVE`, `HOLIDAY`, or `WEEKOFF` for each closed date without punches, for users with a shift assignment, over the last 31 days. A day closes at the later of local midnight and the shift end plus `dayCloseBufferMinutes` (default 3 hours), so a night shift's absence appears the next morning. Users without a shift assignment get no absences.
- **Finalized days** (`attendance_days.finalizedAt`) are older than the site's `regularizationWindowDays` and never change again, even when a holiday or assignment for that date changes. Fixing one needs the regularization flow (a later step); do not update the row by hand.
- **If stored days stay stale,** check that the worker is running and its logs for `Recompute sweep failed (<step>)`, `Absence detection failed for user <id>`, and `Finalization failed for user <id> on <date>`.

## Timesheets

- **Existing tenants:** after deploying deliverable 11, run `npm run roles:sync` once with the owner role so existing system roles receive `timesheets:read` and `timesheets:approve`. It is idempotent and safe to rerun. Newly created tenants receive the current system-role definitions automatically.
- **Access:** Tenant Admin, HR Admin, and Manager roles include `timesheets:read` and `timesheets:approve`; Employee has `timesheets:read` for their own entries. Site Admin has neither key by default. A `permission-denied` response means the actor lacks the key; `out-of-scope` means the actor has it but does not reach that user. Nobody may approve or reject their own week.
- **Tolerance:** the tenant setting `timesheets.workLogToleranceMinutes` defaults to 30 minutes and accepts 0 to 480. A Tenant Admin (or other tenant-scope `settings:write` holder) changes it with `PATCH /api/v1/timesheets/settings`. The week view warns when logged minutes exceed attended worked minutes plus this tolerance; it never blocks submission.
- **No worker or migration:** timesheets have no background queue, and deliverable 11 adds no database migration. Entries, submission, decisions, and utilization are handled by the API against the existing RLS-protected `time_entries` table. A Redis or worker restart is not a timesheet recovery step.

## Rate limits and lockout behavior

- **Limits:** 5 failed attempts per 15 minutes per account, and per client IP, on login, MFA codes, and reset codes. Every reset request counts, not just failures. Over the limit, the response is 429 with `Retry-After`. These counters are in Redis and expire on their own. There is nothing to clear by hand.
- **When Redis is down,** login, password reset, and MFA return 503 `rate-limit-unavailable`. They are refused, not let through. Signed-in users keep working: other routes are served without the global limit, and each such request logs `Rate limit store unavailable; <method> <path> served without the global limit` at error level. OTP emails are not sent, because the queue is in Redis too. Restore Redis, and requests recover without a restart. The API logs `Redis unavailable` once and `Redis connection restored` once.

## OTP codes

- **Codes:** password reset codes are 6 digits, valid for 10 minutes, single use, and allow 5 wrong tries. A new request replaces the previous code.
- **Delivery:** the worker generates and sends the code, so the worker must be running for codes to go out. A failed send is retried 3 times. After that the user requests a new code.
- **Secrecy:** codes are never logged or stored in plain text. The database holds only a hash, and the queue job holds only the record id. Support cannot look up a code. The user requests a new one.
- **Local development:** email goes to Mailpit (`infra/docker-compose.yml`). The inbox is at `http://127.0.0.1:8025`.
