## Audit log and per-tenant exports (backend, deliverable 14)

The OpenAPI document is the reference for every endpoint, request, and response. This file covers what it does not show. Conventions are defined in `PROJECT_SPEC.md` Section 9.

## Operator tenant provisioning service

The local-only operator service is a separate Nest module started with `npm run tenant:console`. It listens on `127.0.0.1:4010`, uses an `OPERATOR_KEY_FILE` bearer key, and accepts browser requests only from `http://127.0.0.1:3000`. Its routes are exported in OpenAPI for the operator client but are never mounted in the tenant API process. Tenant provisioning runs with the database owner role and uses the existing audited tenant creation flow.

| Method and path | Success | Notes |
|---|---|---|
| `GET /api/v1/operator/tenants` | 200 directory | Returns active tenant name, slug, and timezone. Requires the operator bearer key. |
| `POST /api/v1/operator/tenants` | 201 provisioned tenant | Requires `{ name, slug, timezone, adminName, adminEmail }`. Creates the tenant and initial Tenant Admin and queues the invitation after commit. `invitationQueued: false` means provisioning succeeded but delivery dispatch failed. A duplicate slug returns 409. |

This is a loopback operator contract, not a public tenant API. The frontend operator page is served at `/operator` only on the loopback host.

## OpenAPI document

- The running backend serves it at `/api/v1/openapi.json`, with a browsable UI at `/api/v1/docs`.
- `npm run openapi:export` (backend repo, after `npm run build`) writes the same document to `openapi.json` without connecting to the database or Redis. An e2e test checks that the export equals the served document.
- Backend CI publishes it as the `openapi-<commit>` artifact on every run. The frontend pins one copy (frontend repo, `openapi/`) with `npm run api:pull -- --sha <backend commit>` and generates its client from it.

## Conventions in use

- Base path `/api/v1`. JSON bodies.
- **Errors** are RFC 9457 Problem Details with content type `application/problem+json`. Fields: `type`, `title`, `status`, `detail` (optional), `instance` (the path, without the query), `requestId`, and `errors: [{ field, messages }]` for validation failures. Domain errors use `type: urn:task-tracker:problem:<code>`. Plain HTTP errors (404, 405, and so on) use `about:blank`. Clients branch on `type`, never on `title` or `detail`.
- **Request ID.** Every response has `X-Request-Id`. A client-supplied value is reused if it matches `[A-Za-z0-9._-]{1,128}`.
- **Authentication** is a session cookie, `__Host-tt_session` (`tt_session` in local development). It is `HttpOnly`, so the browser sends it and scripts cannot read it. Every route needs a session unless it is marked public.
- **Authorization.** Every route is public, open to any signed-in user (self-service), or needs named permissions. A route needing a permission the user does not hold at any scope returns 403 `permission-denied`. Holding it, but not for the user or place in the request, returns 403 `out-of-scope`. A record in another tenant, or one that does not exist, returns 404 `not-found`. Permissions are read on every request, so a role change applies to the user's next request.
- **Origin check.** `POST`, `PUT`, `PATCH`, and `DELETE` need an `Origin` (or, without it, a `Referer`) that matches `APP_BASE_URL`. Browsers send it on their own. Scripts and tests must set it. Otherwise the response is 403 `cross-origin-request`.
- **Rate limits.** Responses carry `RateLimit-Limit`, `RateLimit-Remaining`, and `RateLimit-Reset` (seconds until the window resets) for the global limit of 120 requests per minute per IP. Over a limit, the response is 429 `too-many-attempts` (auth attempts) or 429 `about:blank` (global), both with `Retry-After` in seconds.
- **Rate-limit store outage.** Login, password reset, and `/auth/mfa/*` return 503 `rate-limit-unavailable` with `Retry-After: 60`. Other routes are served without the global limit and without `RateLimit-*` headers.

## Auth (`/api/v1/auth`)

| Method and path | Session | Success | Notes |
|---|---|---|---|
| `POST /login` | public | 200 `{ mfaRequired }`, sets the cookie | Every failure is 401 `invalid-credentials`. |
| `POST /logout` | any, including MFA pending | 204, clears the cookie | |
| `GET /session` | verified | 200 `{ userId, tenantId, sessionId, hasAttendanceConsent }` | `hasAttendanceConsent` is false until the user accepts attendance location consent. |
| `POST /password-reset/request` | public | 202, empty | Same response whether the account exists or not. |
| `POST /password-reset/confirm` | public | 204 | Every wrong or expired code is 400 `invalid-otp`. Revokes all sessions. |
| `POST /consent` | verified | 204 | Records `consentVersion` and `consentAt`. |
| `POST /mfa/enroll` | verified | 200 `{ secret, otpauthUri }` | 409 `mfa-state` if MFA is already on. |
| `POST /mfa/confirm` | verified | 200 `{ recoveryCodes }` | Recovery codes are shown only here. |
| `POST /mfa/verify` | MFA pending | 204 | Exactly one of `code` or `recoveryCode`. |
| `GET /me` | verified | 200 `{ userId, tenantId, tenantName, name, email, permissions, grants }` | Includes the tenant display name for authenticated workspace chrome. Permissions and grants are for UI hints only; the server checks every request. |

A session from a password login of a user with MFA is "MFA pending" until `/mfa/verify` succeeds. Every other route then returns 403 `mfa-required`. Other error codes: 401 `unauthenticated`, 400 `invalid-mfa-code`, 400 `validation-failed`.

## Admin (`/api/v1/admin`)

All routes need a verified session. Every change writes an audit row with before and after values in the same transaction.

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `GET /permissions` | `roles:manage` | 200 `{ permissions }` | The catalog. Roles can hold only these keys. |
| `GET /roles` | `roles:manage` | 200 role list | System roles first. |
| `POST /roles` | `roles:manage` at tenant scope | 201 role | `{ name, description?, permissions }`. Each key must be held at tenant scope (403 `permission-denied`). 409 `role-name-taken`. |
| `PATCH /roles/:roleId` | `roles:manage` at tenant scope | 200 role | Any of `name`, `description`, `permissions` (replaces the list). System roles return 409 `system-role-immutable`. |
| `GET /users/:userId/role-assignments` | `roles:manage` reaching the user | 200 assignment list | |
| `POST /role-assignments` | `roles:manage` reaching the user and the scope | 201 assignment | `{ userId, roleId, scope, scopeId? }`. `scope` is `TENANT`, `LEGAL_ENTITY`, `SITE`, `DEPARTMENT`, `TEAM`, `SELF`, or `REPORTS`. `scopeId` is required for the four middle scopes and must be empty for the others (400). The actor must hold every permission of the role at a covering scope. 409 `role-assignment-exists`. |
| `DELETE /role-assignments/:assignmentId` | as for creating it | 204 | 409 `last-tenant-admin` for the last active Tenant Admin. |
| `POST /users/:userId/unlock` | `users:write` reaching the user | 200 `{ result: "unlocked" \| "not-locked" }` | |
| `POST /users/:userId/mfa-reset` | `users:write` reaching the user | 200 `{ result: "reset" \| "not-enrolled" }` | Turns MFA off, deletes recovery codes, signs the user out everywhere, and emails them a notice (through the worker). Refused (403) if the user holds an account-administration permission the actor lacks. |

## Tenant settings (`/api/v1/admin/tenant-settings`)

All routes require a verified session with `settings:write` at tenant scope. Settings updates write an append-only audit row in the same transaction. Tenant settings are isolated by the authenticated tenant; no tenant id is accepted from the client.

| Method and path | Success | Notes |
|---|---|---|
| `GET /admin/tenant-settings` | 200 settings | Returns timezone, locale, branding, fixed password rules (`12–128` characters and not the email), and the effective session policy. |
| `PATCH /admin/tenant-settings` | 200 settings | Partial update of `timezone`, `locale` (`en` or `hi`), branding `accent` and a tenant-scoped `logoKey`, or `session` (`idleMinutes` 5–1440, `absoluteHours` 1–720, `maxConcurrent` 1–50). A tenant timezone cannot change after any punch exists (`409 tenant-timezone-locked`). |
| `POST /admin/tenant-settings/logo-upload` | 201 upload details | Returns a five-minute presigned `PUT` URL for a tenant-prefixed PNG, JPEG, or WebP logo up to 2 MiB. The declared content type and length are signed. Storage unavailable returns `503 tenant-logo-storage-unavailable`. |

The logo upload response contains `{ key, uploadUrl, method, headers, maxBytes, expiresAt }`. The client stores the returned `key` through the settings PATCH; arbitrary keys and keys belonging to another tenant are rejected. SVG is not accepted.

## Org structure (`/api/v1`)

All routes need a verified session. Reads need `org:read` and show only units in the caller's scope; a single unit outside it is 403 `out-of-scope`. Every change writes an audit row with before and after values in the same transaction.

Each of `legal-entities`, `sites`, `departments`, and `teams` has:

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `GET /<units>` | `org:read` | 200 `{ items, nextCursor }` | `?limit` (1 to 100, default 50) and `?cursor` (opaque, from `nextCursor`). Ordered by name. Filters: sites `?legalEntityId`, departments `?parentId`, teams `?departmentId`. |
| `GET /<units>/:id` | `org:read` covering the unit | 200 unit | 404 for a deactivated unit. |
| `POST /<units>` | `org:write` at tenant scope | 201 unit | Legal entity `{ name }`. Site `{ name, timezone, address?, legalEntityId? }`. Department `{ name, parentId? }`. Team `{ name, departmentId?, managerId? }`. |
| `PATCH /<units>/:id` | `org:write` covering the unit; tenant scope to change the parent | 200 unit | Any of the create fields. `null` clears an optional field. |
| `DELETE /<units>/:id` | `org:write` at tenant scope | 204 | Deactivates (sets `deletedAt`). 409 `org-unit-in-use` while anything depends on it. |

`GET /org-tree` (`org:read`) returns `{ legalEntities: [{ id, name, sites }], sites, departments: [{ id, name, departments, teams }], teams }`. The top-level `sites`, `departments`, and `teams` hold units with no parent, or whose parent is outside the caller's scope.

Errors: 409 `org-name-taken` (same name, ignoring case, under the same parent); 409 `site-timezone-locked` (a site's timezone change after punches were recorded there); 409 `org-unit-in-use` with `blockers: [{ kind, count }]`, where `kind` is one of `sites`, `departments`, `teams`, `active-users`, `geofences`, `holidays`, `role-assignments`; 400 `validation-failed` for an invalid timezone (`timezone`), an unknown or other-tenant parent or manager, a department cycle or a depth over 5 (`parentId`), and a manager who is not an active user (`managerId`).

## Attendance configuration (`/api/v1`)

All routes need a verified session. Reads need `org:read` and show only what is in the caller's scope, except the assignment list, which uses `attendance:read`. Every change writes an audit row with before and after values in the same transaction. Lists take `?limit` (1 to 100, default 50) and `?cursor` and return `{ items, nextCursor }`. Calendar dates are `YYYY-MM-DD` with no time or zone. Times of day are `HH:mm`, 24-hour, local to the site.

**Attendance policy.** Fields: `outsideFencePolicy` (`BLOCK`, `FLAG`, `ALLOW`), `accuracyThresholdM` (5 to 1000), `duplicatePunchWindowSeconds` (10 to 600), `clockSkewLimitMinutes` (1 to 60), `impossibleTravelKmh` (50 to 1200), `regularizationWindowDays` (1 to 60; also how long until a day is finalized), `dayCloseBufferMinutes` (0 to 720: a day closes this long after its shift ends, never before local midnight), and `selfieRequired` (boolean). The effective policy for a site is the defaults (from `GEO_OUTSIDE_FENCE_DEFAULT`, `GEO_ACCURACY_THRESHOLD_M`, and fixed values 60, 5, 250, 7, 180, `false`), then the tenant's overrides, then the site's.

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `GET /attendance-policy` | `org:read` | 200 `{ defaults, overrides, effective }` | The tenant's policy. |
| `PATCH /attendance-policy` | `settings:write` at tenant scope | 200 as above | Any policy field. `null` removes the tenant's override for that field. Other tenant settings are kept. |
| `GET /sites/:siteId/attendance-policy` | `org:read` covering the site | 200 `{ siteId, tenant, overrides, effective }` | `tenant` is the tenant's effective policy; `overrides` are the site's own values. |
| `PATCH /sites/:siteId/attendance-policy` | `attendance:configure` covering the site | 200 as above | Any policy field; `null` removes the site's override. |

**Geofences** (under a site; never deleted, because punches refer to them).

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `GET /sites/:siteId/geofences` | `org:read` covering the site | 200 page | Ordered by name. `?active=true\|false`. |
| `GET /sites/:siteId/geofences/:geofenceId` | `org:read` covering the site | 200 geofence | `{ id, siteId, name, center: { lat, lng }, radiusM, active, createdAt, updatedAt }`. |
| `POST /sites/:siteId/geofences` | `geofences:write` covering the site | 201 geofence | `{ name, center: { lat, lng }, radiusM? }`. Latitude -90 to 90, longitude -180 to 180 (rounded to 6 decimals), radius 20 to 5000 m (default 500). At most 20 active per site (409 `geofence-limit-reached` with `limit`). |
| `PATCH /sites/:siteId/geofences/:geofenceId` | as for POST | 200 geofence | Any of `name`, `center`, `radiusM`. 409 `geofence-inactive` for a deactivated one. |
| `DELETE /sites/:siteId/geofences/:geofenceId` | as for POST | 204 | Deactivates. 409 `last-geofence-required` for the site's last active geofence while its effective policy is `BLOCK`; 409 `geofence-inactive` if already deactivated. |

**Shifts.**

Shift requests and responses include `flexWindowMinutes` and `halfDayPercent` (0–100, default 50). On create, omit the window or use null for fixed shifts. PATCH preserves omitted fields and null switches back to fixed. Zero means unrestricted starts. A positive window is the minutes from the preferred start through the latest start on the same local date. For all modes the target is the nominal duration less breakMinutes. For example, 07:00–15:30, breakMinutes 30 and flexWindowMinutes 240 gives eight net hours and a latest start of 11:00. The 16-hour limit includes the break.

For flexible days `GET /attendance/me/schedule` adds `flexible` with requiredMinutes, workedMinutes, remainingMinutes and expectedOut (ISO timestamp or null before first IN). The estimate treats an open session as ending now. The stored day uses completed pairs only. After checkout earlyOutMinutes represents the shortage for flexible shifts. Attendance register rows and exports append shift type, target, shortage, expected checkout and completion percentage.

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `GET /shifts`, `GET /shifts/:shiftId` | `org:read` | 200 page or shift | Ordered by name. `{ id, name, startTime, endTime, overnight, durationMinutes, breakMinutes, graceMinutes, workingDays, overtimeThresholdMinutes, createdAt, updatedAt }`. |
| `POST /shifts` | `attendance:configure` at tenant scope | 201 shift | `{ name, startTime, endTime, breakMinutes?, graceMinutes?, workingDays, overtimeThresholdMinutes? }`. An `endTime` at or before `startTime` ends the next day. At most 16 hours (400 on `endTime`; equal times are 24 hours). The break must be shorter than the shift (400 on `breakMinutes`). Grace 0 to 120, overtime threshold 0 to 480 (both default 0). `workingDays`: 1 to 7 of `MON` … `SUN`. 409 `shift-name-taken` (ignoring case, among live shifts). |
| `PATCH /shifts/:shiftId` | as for POST | 200 shift | Any create field; the merged timing is checked again. |
| `DELETE /shifts/:shiftId` | as for POST | 204 | Deactivates. 409 `shift-in-use` with `assignmentCount` while any assignment ends today or later (or has no end). |

**Shift assignments.** `effectiveFrom` and optional `effectiveTo` (inclusive; `null` is open-ended). "Today" is the user's site's date, or the tenant's when the user has no site.

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `GET /shift-assignments` | `attendance:read` reaching the user | 200 page | Ordered by `effectiveFrom`. `?userId`, `?shiftId`, `?activeOn` (a date). Items are `{ id, userId, shiftId, effectiveFrom, effectiveTo, createdAt, updatedAt }`. |
| `POST /shift-assignments` | `attendance:configure` reaching the user | 201 assignment | `{ userId, shiftId, effectiveFrom, effectiveTo? }`. The user must be active or invited (400 on `userId`), and the shift live (400 on `shiftId`). 404 for an unknown user. |
| `POST /shift-assignments/bulk` | `attendance:configure` reaching every user | 201 `{ createdCount, assignments }` | `{ userIds, shiftId, effectiveFrom, effectiveTo? }`, 1 to 500 distinct users. All or none. An unknown or deactivated user is 400 on `userIds`; users outside scope are 403 `out-of-scope` with `userIds`. |
| `PATCH /shift-assignments/:assignmentId` | `attendance:configure` reaching the user | 200 assignment | `effectiveFrom` and/or `effectiveTo`. A date before today can't change, and can't be set (400). End a started assignment with `effectiveTo` of today or later. |
| `DELETE /shift-assignments/:assignmentId` | as for PATCH | 204 | Only before it starts; otherwise 409 `shift-assignment-started`. |

Overlapping ranges for the same user are refused with 409 `shift-assignment-overlap` and `conflicts: [{ userId, assignmentId, shiftId, effectiveFrom, effectiveTo }]`, also when two requests race.

**Holidays.** Tenant-wide (`siteId` `null`) or for one site, one per scope and date.

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `GET /holidays` | `org:read` | 200 page | Tenant-wide holidays and those of sites the caller can see, ordered by date. `?siteId` (that site's and tenant-wide), `?siteOnly=true` (that site's only), `?from`, `?to`. |
| `GET /holidays/:holidayId` | `org:read` covering the site, if any | 200 holiday | `{ id, siteId, name, date, createdAt, updatedAt }`. |
| `POST /holidays` | `attendance:configure` at tenant scope, or covering the site | 201 holiday | `{ name, date, siteId? }`. 409 `holiday-exists`. |
| `PATCH /holidays/:holidayId` | as for POST, for its scope | 200 holiday | `name` and/or `date`. The scope can't change (create a new one). |
| `DELETE /holidays/:holidayId` | as for PATCH | 204 | Deletes the row. |

Errors: 400 `validation-failed` for out-of-range values, bad dates and times, `effectiveTo` before `effectiveFrom`, and dates outside 2000-01-01 to 2100-12-31; 403 `out-of-scope` for a site or user outside your grant; 404 `not-found` for another tenant's or a deactivated row.

## Attendance punch (`/api/v1/attendance`)

Both routes need a verified session and `attendance:write`, and act for the session user only. The body has no user field: sending `userId` (or any unknown field) is 400. The server sets the time, site, geofence, flags, and status.

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `POST /punch` | `attendance:write` | 201 `{ punch, day, punchSession, replayed: false }`; 200 with `Idempotent-Replayed: true` and `replayed: true` for a replay | `punchSession` is authoritative post-request state. Body below. Also 201 for a punch rejected by a `BLOCK` policy: it is saved with `status: REJECTED` and `rejectionReason`. |
| `POST /selfie-uploads` | `attendance:write` | 201 `{ key, uploadUrl, method: "PUT", headers, maxBytes, expiresAt }` | A presigned upload for one selfie, valid for 5 minutes. PUT the JPEG (at most 2 MB, `Content-Type: image/jpeg`) to `uploadUrl`, then send `key` as `selfieKey`. 503 `selfie-storage-unavailable` without storage. |

**Punch body.** `type` (`IN` or `OUT`), `lat` (-90 to 90), `lng` (-180 to 180), `accuracyM` (0 to 50000, metres), `clientTime` (ISO 8601 with an offset or `Z`: the device's clock at the moment of the punch), and optionally `deviceId` and `selfieKey`. The idempotency key is a client-generated UUID in the `Idempotency-Key` header or as `idempotencyKey`; one is required, and if both are sent they must match (400). Keys are per user and compared without case.

Both `POST /punch` and `GET /reports/today` return `punchSession: { open, startedAt }`, calculated with the same latest-counted-punch and work-date-close rule used to validate the next punch. Clients use `punchSession.open` for the next punch direction; day `firstIn`/`lastOut` are totals and do not identify the latest session.

**Response.** `punch`: `{ id, type, serverTime, clientTime, position: { lat, lng }, accuracyM, status (ACCEPTED, FLAGGED, REJECTED), flags, rejectionReason (OUTSIDE_GEOFENCE, NO_ACTIVE_GEOFENCE, or null), geofenceId (the nearest active fence), withinGeofence, distanceM, siteId, workDate, selfieKey, source }`. `day`: the attendance day the punch belongs to, computed at response time: `{ workDate, status, firstIn, lastOut, workedMinutes, lateMinutes, earlyOutMinutes, overtimeMinutes, breakMinutes, reviewFlags, shift }`, where `shift` is the timing used (`{ shiftId, startTime, endTime, breakMinutes, graceMinutes, overtimeThresholdMinutes, workingDays }`) or `null`, and `reviewFlags` lists `WORKED_ON_LEAVE`, `WORKED_ON_HOLIDAY`, and `WORKED_ON_WEEKOFF` when the user punched on such a day (the punches still decide the status), and `PUNCH_REJECTED_ON_REVIEW` when a reviewer rejected one of the day's punches. Day statuses: `PRESENT`, `ABSENT`, `LEAVE` (approved full-day leave), `HOLIDAY`, `WEEKOFF`, `INCOMPLETE` (checked in, not out; or checked out with no counted check-in, after a review rejects it), `HALF_DAY`, and `REGULARIZATION_PENDING` (the user has an open regularization request for the date; the minutes are still computed and stored, the day is stored only when it would be without the request, and it is not finalized until the request closes); precedence in `docs/DECISIONS.md`, "Attendance day precedence". The stored day is written by the worker shortly after. The worker also stores `ABSENT`, `LEAVE`, `HOLIDAY`, and `WEEKOFF` days for closed dates without punches, and finalizes days once they are older than `regularizationWindowDays`; a finalized day no longer changes. There is no endpoint to read stored days yet.

**Read `punch.status`, not the HTTP code.** A punch rejected by `BLOCK` is 201, a replay is 200, and both carry a punch. Whether the punch counts is `punch.status`: `ACCEPTED` and `FLAGGED` count, `REJECTED` does not (show `rejectionReason`). Only refusals (4xx with Problem Details) save nothing.

**Selfies.** Stored in a private bucket; there is no public URL. Viewing one (a later step) will be through a short-lived signed URL, issued only after a permission and scope check on the punch. Deleting selfies after the retention period is a Phase 2 worker job; until then they are kept.

**Evaluation order** (`PROJECT_SPEC.md` Section 8.3.2; order in `docs/DECISIONS.md`, "Punch evaluation"):

1. **Idempotency.** A known key returns the stored punch (200). The new payload is ignored.
2. **Duplicate.** The same `type` as the last counted punch within `duplicatePunchWindowSeconds` (inclusive) returns that punch (200). Rejected punches don't count.
3. **State.** `IN` with an open session is 409 `already-checked-in`; `OUT` without one is 409 `not-checked-in`. A check-in with no check-out stays open until its work date closes (the later of the next local midnight and the shift end plus `dayCloseBufferMinutes`); then a new check-in is allowed and the old day stays `INCOMPLETE`.
4. **Selfie.** If the effective policy has `selfieRequired`, a punch without `selfieKey` is 422 `selfie-required`.
5. **Flags.** The geofence distance, then `LOW_ACCURACY` (accuracy over `accuracyThresholdM`), then the outside-fence policy (`BLOCK` rejects with `OUTSIDE_GEOFENCE` or, with no active fence, `NO_ACTIVE_GEOFENCE`; `FLAG` adds `OUTSIDE_GEOFENCE`; `ALLOW` passes), then `CLOCK_SKEW` (`clientTime` more than `clockSkewLimitMinutes` from the server), then `IMPOSSIBLE_TRAVEL` (over `impossibleTravelKmh` from the last accepted or flagged punch, after subtracting both fixes' accuracy; rejected punches are skipped), then `STATIC_LOCATION` (this punch and the 4 before it at identical coordinates to 6 decimals). A value exactly at a limit passes. Any flag makes the punch `FLAGGED`.

Steps 1 to 4 save nothing when they answer. Otherwise the punch is saved with its audit row (`punch.created`, without coordinates) in one transaction.

Other errors: 403 `consent-required` until the user has recorded location consent (`POST /auth/consent`); 400 on `selfieKey` for a key that is not the caller's own upload, not uploaded yet, not a JPEG of at most 2 MB, or already used for a punch; 503 `selfie-storage-unavailable` when a selfie can't be checked. While Redis is down, punches still save; the day is recomputed by the worker's sweep within 5 minutes of Redis coming back.

**Changes that recompute days.** Creating, moving, or deleting a holiday, and creating, changing, or deleting a shift assignment, recompute the affected dates of the last 62 days that are not finalized, in the worker, shortly after the response. The response does not wait for it. Regularization requests recompute their day in their own transaction instead (below).

### Offline queue contract

**The backend sync endpoint is built.** `POST /api/v1/attendance/punches/sync` replays the queued punches through the ordinary punch pipeline, oldest first, so the PWA queue (the remaining frontend step) posts to it. Do not send queued punches to `POST /punch` with a changed `clientTime` until the PWA step is done.

Each queued item:

```json
{
  "idempotencyKey": "00000000-0000-4000-8000-000000000001",
  "punch": { "type": "IN", "lat": 18.520400, "lng": 73.856700, "accuracyM": 12, "selfieKey": null },
  "capturedAt": "2026-12-05T09:02:11.481+05:30",
  "device": {
    "deviceId": "pwa-3f9c2a",
    "sequence": 41,
    "signature": "base64url(ECDSA P-256 SHA-256 over the canonical item)"
  }
}
```

- `idempotencyKey`: generated when the punch is captured and never changed, so a retry, a replay after reconnecting, and a duplicate upload all resolve to one punch.
- `punch`: the `POST /punch` body without `clientTime`.
- `capturedAt`: the device clock at capture, with its offset. This is the original timestamp. The server records its own receive time and evaluates clock skew against the device's clock offset reported at sync, not against the delay in the queue.
- `device.sequence`: increases by one per captured punch on that device, so gaps and reordering are visible.
- `device.signature`: made with a non-extractable key pair the PWA creates once per device (WebCrypto), whose public key is registered with the device. The signed bytes are the item without `signature`, serialized as JSON with keys in the order shown and no whitespace. **The signature is untrusted input**: the key lives on a device the user controls, so a valid signature is evidence for review only. It never proves who or where, never accepts a punch, and never overrides the server's checks; an invalid or missing one is recorded, not trusted.
- **Offline punches keep the client time.** The synced punch's `clientTime` is `capturedAt`, and its work date and day status follow that time; `serverTime` is when the server received it. Every synced punch gets the flag `OFFLINE_SYNC` (added with the sync endpoint), so it is `FLAGGED` and visible to reviewers.
- **Maximum age.** An item older than `OFFLINE_PUNCH_MAX_AGE_MS` (env, default 604800000 = 7 days) is refused with a per-item Problem Details (`offline-sync-item-too-old`, 422). The PWA step fixes its own queue maximum against this.
- Items sync oldest first. Each gets a per-item result like `POST /punch` (the punch, a replay, or the Problem Details of a refusal), so one bad item does not block the rest.

**Endpoint.** `POST /api/v1/attendance/punches/sync` (permission `attendance:write`, the session user only), HTTP 200. Body: `{ items }`, a non-empty array of the queued items above, with unknown fields rejected (400). The response is `{ results }` in the input order (items run oldest first): on success each result is `{ idempotencyKey, replayed, punch, day }`, with `punch` and `day` as `POST /punch` returns them (a replay carries the stored punch and `replayed: true`); on a refusal the result carries `{ idempotencyKey, error }`, where `error` is the RFC 9457 Problem Details of that item (the item-specific refusal such as `offline-sync-item-too-old`, or the pipeline's own refusal, for example `consent-required` 403), with `punch` and `day` absent. Every synced punch stores the `OFFLINE_SYNC` flag: a punch the pipeline would accept is promoted to `FLAGGED` so reviewers see it came from the queue; a rejected punch stays rejected. The `punch.created` audit records the device evidence (`deviceId`, `sequence`, `signature`) without coordinates.

## Attendance regularization (`/api/v1/attendance/regularization-requests`)

A user asks to correct one work date; an approver with `attendance:approve` decides. Rules and design in `docs/DECISIONS.md`, "Regularization requests and approval (deliverable 8d)". All routes need a verified session. Request bodies are whitelisted: unknown fields (including `userId`) are 400.

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `POST /` | `attendance:write` | 201 request | For the session user only. Body below. |
| `GET /mine` | `attendance:write` | 200 `{ items, nextCursor }` of requests | The caller's own requests, newest first. Optional `status` (`PENDING`, `APPROVED`, `REJECTED`, `CANCELLED`), `limit` (1 to 100, default 50), `cursor`. |
| `POST /:requestId/cancel` | `attendance:write` | 200 `{ request, day }` | Own requests only (another user's id is 404). Only while `PENDING`. |
| `GET /pending` | `attendance:approve` | 200 `{ items, nextCursor }` of pending items | Open requests of users the caller's scope covers, excluding the caller's own, oldest first. `limit` and `cursor` as above. |
| `POST /:requestId/approve` | `attendance:approve` | 200 `{ request, day }` | Body `{ comment? }` (at most 500 characters). |
| `POST /:requestId/reject` | `attendance:approve` | 200 `{ request, day }` | Body `{ comment }`, required: 3 to 500 characters after trimming. |

**Create body.** `workDate` (`YYYY-MM-DD`), `correctionType` (`MISSED_IN`, `MISSED_OUT`, `WRONG_TIMES`, `MISSED_BOTH`), `proposedIn` and `proposedOut` (ISO 8601 with an offset or `Z`), and `reason` (10 to 500 characters after trimming). The work date must be today or earlier in the site timezone and no older than `regularizationWindowDays` (checked when the request is made, not when it is decided). The user must have a shift assignment and be in an active period on that date. Both times must lie on the work date in the site timezone (an overnight shift extends the range to its end on the next day), not in the future, with `proposedOut` after `proposedIn` and less than 24 hours apart. The type must fit the day's counted punches: `MISSED_BOTH` needs none, `MISSED_IN` no check-in, `MISSED_OUT` a check-in left open, and `WRONG_TIMES` at least one punch.

**A date that already has an approved correction** can be corrected again, with the same date and window rules, but only with `WRONG_TIMES`. Any other type is 422 `correction-type-mismatch` with `regularized: true`. A date can have at most 3 approved corrections, superseded ones included. A new request beyond that is 409 `date-correction-limit` with `limit`, and the same limit is checked again at approval.

**Request.** `{ id, userId, workDate, correctionType, proposedIn, proposedOut, reason, status, reviewerId, reviewedAt, reviewComment, supersededByRequestId, createdAt, updatedAt }`. `reason` and `reviewComment` are plain text as typed; clients must render them as text, never as HTML. `supersededByRequestId` is set on an approved request once a later approved request for the same date has replaced it; its punches stay stored but no longer count.

**Pending item.** The request, plus `requester` (`{ id, name, employeeCode }`), `supersedesRequestId` (the approved request for that date that approving this one would replace, or `null`), `punches` (that date's punches: `{ id, type, occurredAt, serverTime, status, flags, rejectionReason, source, regularizationRequestId }`), and `day` (the stored day, or `null`). Approvers never see coordinates, accuracy, geofence distances, device ids, or selfies here.

**Decision response** (approve, reject, and cancel). `request`, and `day`: the stored day as recomputed in the same transaction (`{ workDate, status, firstIn, lastOut, workedMinutes, lateMinutes, earlyOutMinutes, overtimeMinutes, breakMinutes, reviewFlags, finalizedAt }`), or `null` when no day is stored yet (for example, today with no punches before the day closes).

- **Approve** adds an `IN` and an `OUT` punch at the proposed times with `source: REGULARIZATION` (no position, `ACCEPTED`, no flags) and recomputes the day. The original punches are kept but no longer count for the day's times. If the date already has an approved correction, that earlier request gets `supersededByRequestId` set to this one in the same transaction; its punches stay stored, and the day is computed from this request's punches only. A day that was already finalized is recomputed and finalized again. Regularization punches are never compared against later device punches (duplicate, open-session, travel, or static-location checks). Before approving, the server checks again that the requester has a shift assignment on the date and is active on it; if not, 409 `requester-not-eligible` with `reason` (`no-shift-assignment` or `not-active-on-date`), the request stays `PENDING`, and it can be rejected.
- **Reject** and **cancel** leave the punches alone and recompute the day in the same transaction, so `day` is already current and no longer shows `REGULARIZATION_PENDING`; it does not wait for the worker. On a date that already had an approved correction, that correction stays in force. A finalized day stays as it was.

Nothing on these routes needs Redis: while it is down, every route here works as usual.

**Limits.** At most 31 open requests per user (409 `too-many-open-requests`) and one per work date (409 `regularization-request-open`); at most 3 approved corrections per user and date (409 `date-correction-limit`); at most 5 new requests per user per day in the site timezone, whatever their status now (429 `regularization-daily-limit` with `limit` and `Retry-After` until local midnight; refused requests don't count).

**Errors.** 422 `regularization-date-in-future`, `regularization-window-closed` (with `windowDays`), `no-shift-assignment`, `not-active-on-date`, `regularization-times-invalid` (with `detail`), and `correction-type-mismatch` (with `correctionType` and `regularized`); 409 `date-correction-limit` on create and approve, as above; 409 `regularization-request-closed` when the request is no longer `PENDING` (also the loser of two concurrent decisions); 409 `requester-not-eligible` on approve, as above; 403 `self-approval-forbidden` for a decision on one's own request, at any scope; 403 `out-of-scope` when the requester is outside the caller's scope; 404 for an unknown id or another tenant's.

**Audit.** `regularization_request.created`, `.cancelled`, `.approved`, and `.rejected`, each with before and after snapshots that keep the lengths of the reason and comment (`reasonLength`, `reviewCommentLength`) but never their text; `punch.created` for each regularization punch (without coordinates); `regularization_request.superseded` on the earlier request when a later approval replaces it (`before` and `after` hold only `id` and `supersededByRequestId`, so both request ids and no text); and `attendance_day.finalized` when an approved day is finalized again.

## Attendance views and flagged-punch review (`/api/v1/attendance`)

Manager and admin views of attendance, plus the review of flagged punches. Design and choices are in `docs/DECISIONS.md`, "Attendance views and flagged-punch review (deliverable 8e)". Every route needs a verified session. Each row is filtered to the people the caller's permission covers (`ScopeService`): an employee with `attendance:read` at self scope sees only themselves. Lists use cursor pagination (`limit` 1 to 100, default 50; `cursor` is the previous page's `nextCursor`, and anything else is 400).

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `GET /live-board` | `attendance:read` | 200 `{ items, nextCursor, asOf }` | People checked in now. Optional `siteId`, `teamId`, `departmentId`. |
| `GET /register` | `attendance:read` | 200 `{ items, nextCursor }` | Stored attendance days. Required `from` and `to`; optional `siteId`, `teamId`, `departmentId`, `userId`, `status`. |
| `GET /me/schedule` | `attendance:read` | 200 `{ workDate, timezone, shift, day, punches }` | Always returns the signed-in user's schedule for the current site-local date (tenant timezone when there is no active site). A missing assignment gives `shift: null`. Punch projections contain only id, type, time, status, and flags; no location, device, or selfie data. `Cache-Control: no-store`. |
| `GET /flagged-punches` | `attendance:approve` | 200 `{ items, nextCursor }` | Flagged punches with no review yet. Optional `siteId`, `teamId`, `departmentId`. `Cache-Control: no-store`. |
| `POST /punches/:punchId/review` | `attendance:approve` | 200 `{ review, day }` | Body `{ decision, comment }`. |
| `GET /punches/:punchId/selfie` | `attendance:read` | 200 `{ url, expiresAt }` | `Cache-Control: no-store`. |
| `GET /day-map` | `attendance:approve` | 200 day map | Query `userId` and `workDate` (`YYYY-MM-DD`). `Cache-Control: no-store`. |

**Live board.** A person is checked in exactly when the punch endpoint would treat them as checked in: their last counted device punch is an `IN`, and its work date has not closed yet. A work date closes at the later of the next local midnight and the shift end plus `dayCloseBufferMinutes`, using the day's stored shift timing. So a night-shift check-in stays on the board past midnight until its shift end plus the buffer, and a check-in whose day has closed is not shown, even without a check-out. Counted means `ACCEPTED`, or `FLAGGED` with no `REJECTED` review. Regularization punches are ignored. Each item is `{ userId, name, employeeCode, siteId, siteName, lastPunchAt, flagged }`. `siteId` is where the person checked in, and so is the `siteId` filter. The `teamId` and `departmentId` filters use the person's current placement, and a department includes every department under it. Items are sorted by site name, then person name. `asOf` is the server time of the read.

**Register.** `from` and `to` are inclusive work dates. `to` must be on or after `from`, and the range can cover at most 62 days (400 otherwise). Each item is the stored day (`{ id, workDate, status, firstIn, lastOut, workedMinutes, lateMinutes, earlyOutMinutes, overtimeMinutes, breakMinutes, reviewFlags, finalizedAt }`) plus `user` (`{ id, name, employeeCode }`) and `regularization` (`{ applied, supersededCount }`): `applied` is true when an approved correction is in force for the date, so its times are the correction's, and `supersededCount` is how many earlier approved corrections of the date it replaced. Request reasons and comments are never included. Items are sorted by work date, then name, then id. The `siteId`, `teamId`, and `departmentId` filters use the person's current placement, not where each day was worked, and a department includes every department under it. A `userId` outside the caller's scope is 403 `out-of-scope`, and an unknown one is 404.

**Flagged punch.** `{ id, user, type, serverTime, workDate, flags, accuracyM, distanceM, withinGeofence, hasSelfie, site }`, oldest first. `distanceM` is the distance to the nearest active geofence when the punch was made. The caller's own punches are never listed, even at tenant scope. Regularization punches are never listed; they are never flagged.

The board, the register, and the queue never return coordinates, device ids, or selfie keys.

**Review.** `decision` is `ACKNOWLEDGED` or `REJECTED`, and `comment` is 3 to 500 characters after trimming (plain text, never rendered as HTML). Only a `FLAGGED` device punch can be reviewed, and only once.
- An `ACKNOWLEDGED` punch keeps counting as it is.
- A `REJECTED` punch stops counting. It no longer counts for the day's times, the check-in state, the duplicate check, or the impossible-travel anchor; it still counts for the static-location check. The day is recomputed in the same transaction, and `day` shows the result. A finalized day is recomputed and finalized again. The day gets the review flag `PUNCH_REJECTED_ON_REVIEW` (unless a correction is in force), and a day left with a check-out but no check-in before it is `INCOMPLETE`.
- `review` is `{ id, punchId, userId, reviewerId, decision, comment, createdAt }`.
- `day` is the stored day, or `null` when none is stored.

**Selfie.** Returns a presigned GET URL that works for 60 seconds (`expiresAt`). It is allowed for the punch's owner, and for anyone whose `attendance:approve` covers the owner (managers and Site Admins in scope, HR Admin and Tenant Admin tenant-wide). Anyone else, including a peer with `attendance:read`, gets 403 `out-of-scope`. A punch without a selfie is 404. If storage is not configured or not reachable, the response is 503 `selfie-storage-unavailable`. Every view is audited, including a person viewing their own.

**Day map.** `{ userId, workDate, siteId, timezone, punches, geofences }`. `punches` holds every punch toward that date, of any status or source, in the order they happened. Each punch is `{ id, type, occurredAt, serverTime, status, flags, rejectionReason, source, position, accuracyM, distanceM, withinGeofence, geofenceId, hasSelfie, review }`. `position` is `{ lat, lng }`, or `null` for a regularization punch. `review` is `{ decision, reviewerId, reviewedAt }` or `null`. `geofences` holds the site's active geofences and any geofence a punch was inside: `{ id, name, center, radiusM, active }`. A `userId` outside the caller's scope is 403 `out-of-scope`. A person may open their own map only if their `attendance:approve` scope covers them. A view by anyone other than the person is audited.

**Limits.** Per viewer, counted in the database (no Redis): 30 selfie views and 60 map views per 10 minutes. Over the limit, the response is 429 `view-limit-reached` with `limit`, `windowMinutes`, and `Retry-After`. A person's own selfie and map views count toward their limit.

**Errors.** 403 `self-review-forbidden` for a review of one's own punch, at any scope. 403 `out-of-scope` when the punch's owner is outside the caller's scope. 409 `punch-not-reviewable` (with `status`) for a punch that is not `FLAGGED`, or is a regularization punch. 409 `punch-already-reviewed` when the punch has a review, which is also what the loser of two concurrent reviews gets. 404 for an unknown punch or another tenant's.

**Audit.** Each entry is written in the same transaction as the action.
- `punch.reviewed` (entity `PunchReview`): `{ punchId, userId, reviewerId, decision, commentLength }`. The comment's text is never stored in the audit log.
- `attendance_day.finalized`: when a rejection re-finalizes a finalized day, with `punchReviewId`.
- `punch.selfie_viewed` (entity `Punch`): `{ userId, expiresAt }`.
- `attendance.map_viewed` (entity `User`): `{ workDate, punchCount }`.

## Tasks (`/api/v1`)

Task summaries and details include `assigneeName`, `assignedByName` and `automaticAssignment`. Use `assigneeId` for writes. A null ID means unassigned. A null name with a present ID means the name is unavailable. Task activity includes `actorName`. Audit pages include a `taskPeople` lookup for task actors and snapshot assignees. Raw snapshots and exports retain their identifiers.

Offline PATCH and move requests may send a UUID in `Idempotency-Key`. Retry the same body, including the original version, under the same account. A matching retry returns the currently visible task without repeating activities or notifications. Keys are scoped to the tenant, actor, task and operation. Use a new key for a different edit.

Core tasks, statuses, Kanban ordering, watchers, activity, comments, attachments, recurrence, and overdue reminders (steps 9a–9c). Design and choices are in `docs/DECISIONS.md`, "Tasks core (deliverable 9a)", "Kanban ordering (deliverable 9a)", and "Recurrence and overdue reminders (deliverable 9c)". Every route needs a verified session. Task writes do not depend on Redis; recurrence and reminder delivery run in the worker every 15 minutes.

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `GET /task-statuses` | `tasks:read` | 200 `[status]` | Live statuses in position order. `?includeInactive=true` adds deactivated ones after them. |
| `POST /task-statuses` | `settings:write` (tenant) | 201 status | `{ name, category, position? }`. Without `position`, it goes last. |
| `PATCH /task-statuses/:statusId` | `settings:write` (tenant) | 200 status | Any of `name`, `category`, `position`. |
| `DELETE /task-statuses/:statusId` | `settings:write` (tenant) | 200 status | Deactivates; never deletes. |
| `POST /tasks` | `tasks:write` | 201 task | `{ title, description?, priority?, statusId?, assigneeId?, startAt?, dueAt?, parentId?, recurrenceRule? }`. |
| `GET /tasks` | `tasks:read` | 200 `{ items, nextCursor }` | Visible tasks; filters and sorts below. |
| `GET /tasks/mine` | `tasks:read` | 200 `{ items, nextCursor }` | The same, for tasks assigned to the caller. `assigneeId` is not accepted. |
| `GET /tasks/board` | `tasks:read` | 200 `{ columns: [{ status, items, nextCursor }] }` | Every live status in position order. `?limit` per column (1 to 100, default 20) and the list filters `assigneeId`, `creatorId`, `priority`, `hasParent`, `watching`, `q`, and `archived`. |
| `GET /tasks/board/:statusId` | `tasks:read` | 200 `{ items, nextCursor }` | One column's next page: `?cursor` from the board, the same `limit` and filters. 404 for an unknown status. |
| `GET /tasks/:taskId` | `tasks:read` | 200 task | |
| `PATCH /tasks/:taskId` | `tasks:write` | 200 task | `{ version, ... }` with any create field except `parentId`; `null` clears an optional one. |
| `POST /tasks/:taskId/move` | `tasks:write` | 200 task | `{ version, statusId, afterTaskId? }`. `afterTaskId` null or absent puts the task at the top. |
| `DELETE /tasks/:taskId?version=` | `tasks:write` | 200 task | Archives (soft delete). |
| `POST /tasks/:taskId/restore` | `tasks:write` | 200 task | `{ version }`. |
| `GET /tasks/:taskId/activity` | `tasks:read` | 200 `{ items, nextCursor }` | Newest first. |
| `GET /tasks/:taskId/watchers` | `tasks:read` | 200 `{ items: [{ userId, name, createdAt }], nextCursor }` | Ordered by name. |
| `POST /tasks/:taskId/watchers` | `tasks:read` | 204 | `{ userId }`. Idempotent. |
| `DELETE /tasks/:taskId/watchers/:userId` | `tasks:read` | 204 | Idempotent. |
| `POST /tasks/:taskId/comments` | `tasks:read` | 201 comment | `{ body }`. Plain text, 1 to 5000 characters after trimming. |
| `GET /tasks/:taskId/comments` | `tasks:read` | 200 `{ items, nextCursor }` | Newest first; `limit` 1 to 100 (default 50). |
| `PATCH /tasks/comments/:commentId` | `tasks:read` | 200 comment | `{ body }`. Only the author may edit. |
| `DELETE /tasks/comments/:commentId` | `tasks:read` | 204 | Only the author may remove; soft-deletes the comment. |
| `POST /tasks/:taskId/attachments/url` | `tasks:read` | 201 attachment | `{ fileName, contentType, sizeBytes }`. Creates attachment metadata and returns a 5-minute presigned PUT URL and `objectKey`. Max 20 live attachments per task; each declared size is 1 byte to 25 MiB. Requires configured S3 storage (503 otherwise). |
| `GET /tasks/:taskId/attachments` | `tasks:read` | 200 `[attachment]` | Live attachment metadata; `uploadUrl` is null. |
| `DELETE /tasks/attachments/:attachmentId` | `tasks:read` | 204 | Soft-deletes the attachment metadata. |

A comment response is `{ id, taskId, authorId, body, mentionedUserIds, deletedAt, createdAt, updatedAt }`. Comments are plain text and must never be rendered as HTML. A mention is written as `@[user-uuid]`; only active users in the task's tenant are included in `mentionedUserIds`. The author can create at most 10 comments per task per rolling minute (429 `comment-rate-limit`). Mention notifications are delivered through the authenticated inbox and enabled external channels. Attachment objects are uploaded directly to the signed URL using the exact declared `Content-Type` and `Content-Length`; the signed URL is temporary and must not be persisted or shared.

**Task.** `{ id, title, description, status: { id, name, category }, priority, assigneeId, creatorId, parentId, startAt, dueAt, completedAt, overdue, recurrenceRule, recurrenceTimeZone, recurrenceSourceId, recurrenceDate, version, archivedAt, createdAt, updatedAt, subtaskCount, openSubtaskCount, watching }`. Write responses add `warnings`. List and board items leave out `description`, `subtaskCount`, `openSubtaskCount`, and `watching`.

**Status.** `{ id, name, category, position, active, createdAt, updatedAt }`. `category` is `TODO`, `IN_PROGRESS`, `REVIEW`, or `DONE`. Names are 1 to 50 characters, unique among live statuses ignoring case (409 `task-status-name-taken`). At most 20 live statuses (409 `task-status-limit`, with `limit`). Deactivating a status, or changing its category, while any task uses it (archived ones included) is 409 `task-status-in-use` with `taskCount` and `archivedTaskCount`. A change that would leave no live `TODO` or `DONE` status is 409 `task-status-category-required` with `category`. A deactivated status is 409 `task-status-inactive` on `PATCH` and `DELETE`, and 400 on `statusId` in task requests.

`POST /tasks` accepts `{ recurrenceRule? }` in addition to the fields above. `PATCH /tasks/:taskId` accepts `recurrenceRule` (a string sets or replaces the series rule; `null` removes recurrence). Supported RFC 5545 clauses are `FREQ=DAILY|WEEKLY|MONTHLY`, optional `INTERVAL=1..30`, weekly `BYDAY` without ordinal weekdays, monthly `BYMONTHDAY=1..28`, and either `COUNT=1..1000` or `UNTIL=YYYYMMDD` / UTC timestamp. One RRULE only; unsupported clauses, invalid values, subtasks, or a rule without a later occurrence are rejected with 400 on `recurrenceRule`. The series master uses `dueAt`, then `startAt`, then creation time as its start; future occurrences retain that local wall-clock time in the creator's timezone (tenant timezone fallback). The recurring master is exposed as a normal task; generated occurrence tasks are independent and carry `recurrenceSourceId` and local `recurrenceDate` internally.

The worker materializes occurrences through the next 30 days every 15 minutes. Instances inherit the series fields as they stand at generation time, can be edited or archived independently, and are unique per series and local date. Archiving the master stops future generation but leaves existing instances unchanged.

Every 15 minutes, the worker queues one overdue reminder per live task and local day when `dueAt < now` and status is not `DONE`, to its active assignee (or creator when unassigned). It creates one in-app notification and one email notification; notification keys deduplicate concurrent runs and retries. Archived and completed tasks receive none. Email uses the recipient's locale (English or Hindi, with English fallback). Delivery failures update the notification to `FAILED` and are retried by BullMQ; the database row remains the durable retry source. See [Notifications](#notifications-apiv1notifications) for inbox and channel behavior.

- `recurrenceRule` and `recurrenceTimeZone` are `null` for ordinary tasks and generated instances; `recurrenceSourceId` and `recurrenceDate` are set on a generated instance only. The instance date is local to the series timezone. `lastReminderLocalDate` is internal and is not returned.
- `priority` is `LOW`, `MEDIUM` (default), `HIGH`, or `URGENT`. `statusId` defaults to the first live `TODO` status.
- `startAt` and `dueAt` are ISO 8601 with an offset (`Z` or `+05:30`) and come back in UTC. `dueAt` may not be before `startAt` (400).
- `completedAt` is set when the task enters a `DONE` status and cleared when it leaves. `overdue` is true when `dueAt` is past and the status is not `DONE`. `archivedAt` is set while archived.
- `parentId` makes a subtask: the parent must be a live, visible, top-level task (400 on `parentId`), with fewer than 50 live subtasks (409 `subtask-limit-reached`, with `limit`).
- `warnings` is `[]`, or `[{ code: 'open-subtasks', openSubtaskCount }]` when a change completes a top-level task whose subtasks are not all done. The change still succeeds.

**Versions.** Every change needs the `version` from the last read and returns the new one. A stale version is 409 `task-version-conflict` with `currentVersion`: read the task again, then retry. A `PATCH` that changes nothing returns the task with the same version.

**Board order.** A new, restored, or re-statused task goes to the end of its column. A move places the task after `afterTaskId`, which must be a live task in the target status that the caller can see, and not the task itself (400 on `afterTaskId`). Columns are ordered by a server-side key that clients never see; use the board's order.

**Archive and restore.** Archiving a top-level task also archives its live subtasks. Restoring it brings back the subtasks archived with it. Restoring a subtask needs its parent live (409 `parent-task-archived`) and under the subtask limit. An archived task cannot be changed, moved, or watched (409 `task-archived`); restoring a live one is 409 `task-not-archived`.

**List filters.** `statusId`, `category`, `assigneeId`, `creatorId`, `priority`, `dueFrom` and `dueTo` (inclusive, ISO 8601 with an offset; `dueTo` before `dueFrom` is 400), `overdue`, `hasParent`, `parentId`, and `watching` (`true` or `false`), `q` (case-insensitive title substring, at most 100 characters; `%`, `_`, and `\` match literally), and `archived` (`exclude` by default, `include`, or `only`). `sort` is `createdAt`, `-createdAt` (default), `dueAt`, `-dueAt`, `priority`, or `-priority`; ties break by id, and tasks without a due date come last in both due-date orders. `limit` is 1 to 100 (default 50). A cursor works only with the sort and filters it came from; a malformed cursor, or one from another sort, is 400 on `cursor`.

**Activity item.** `{ id, type, actorId, changes, userId?, watcher?, createdAt }`. `type` is `CREATED`, `UPDATED`, `STATUS_CHANGED`, `ASSIGNED`, `MOVED`, `ARCHIVED`, `RESTORED`, or `WATCHER_CHANGED`. `changes` is `[{ field, from, to }]` with values for ids, enums, and dates; a `title` or `description` change is listed by name only. A watcher change has `userId` and `watcher` (`added` or `removed`).

**Daily limit.** At most 100 task creations per user per local day (the user's timezone, else their site's, else the tenant's), counted in the database; archived tasks count. Over it: 429 `task-daily-limit` with `limit` and `Retry-After` (seconds until local midnight).

**Audit.** Each change writes an audit entry in the same transaction: `task.created`, `task.updated`, `task.moved` (with `afterTaskId`), `task.archived` (with `subtasksArchived`, or `archivedWithTaskId` on each subtask), `task.restored` (with `subtasksRestored` or `restoredWithTaskId`), `task.watcher_added`, `task.watcher_removed`, `task_status.created`, `task_status.updated`, `task_status.deactivated`, and `task_status.seeded` (SYSTEM, when a tenant gets its default statuses). Snapshots hold ids, enums, dates, and the version, plus `changedFields`; never the title or description.

## Reports and exports (`/api/v1/reports`)

Deliverable 13 provides seven fixed standard reports. Inline reads require `reports:read`; exports and schedules require `reports:export`. Scope is resolved server-side from the caller's effective grants and is persisted on export/schedule rows so workers cannot broaden the request later. The export and schedule scope is a snapshot: later role or reporting-line changes do not expand it.

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `GET /reports/catalog` | `reports:read` | 200 `{ types }` | Lists `attendance-register`, `late-early`, `overtime`, `leave-balances`, `task-completion`, `overdue-tasks`, and `timesheet-utilization`. |
| `GET /reports/types/:type` | `reports:read` | 200 report view | Fixed headers and rows. Overdue tasks and timesheet utilization include optional `taskIds` aligned with the current page of rows. A null entry means no linked task. Task detail access still requires `tasks:read` within scope. Date windows are at most 366 days; invalid or unknown parameters are 400. |
| `GET /reports/today` | `attendance:read` | 200 Today response | Includes caller's own day summary and authoritative `punchSession`, plus effective `accuracyThresholdM` for the caller's assigned site (tenant policy if unassigned), scoped open tasks and leave balances, and in-scope unreviewed flagged-punch count excluding the caller. `Cache-Control: no-store`; no punch location, selfie or device details. |
| `GET /reports/exports` | `reports:export` | 200 export list | Lists only exports requested by the caller. |
| `POST /reports/exports` | `reports:export` | 201 `{ id, status: QUEUED }` | `{ type, format, params? }`, where `format` is `CSV`, `XLSX` or `PDF`. |
| `GET /reports/exports/:exportId` | `reports:export` | 200 export status | A `READY` response contains a signed download URL valid for 15 minutes; another caller receives 404. `Cache-Control: no-store`. |
| `GET /reports/schedules` | `reports:export` | 200 schedule list | Lists the caller’s interval schedules. |
| `POST /reports/schedules` | `reports:export` | 201 schedule | `{ type, format, params?, intervalDays }`, with `intervalDays` from 1 to 366. The worker emails the attachment to the schedule owner. |
| `DELETE /reports/schedules/:scheduleId` | `reports:export` | 200 | Cancels only the caller’s schedule; another caller receives 404. |

For `GET /reports/today`, `dueTasks` includes open tasks due before the next midnight in the tenant timezone, including prior days. Compare each `dueAt` with the response's `asOf` to identify overdue work. The optional `startingTasks` array contains `id`, `title`, `priority` and `startAt` for tasks starting on the tenant date with a later deadline or no deadline. Each task appears in at most one array.

Exports use durable `QUEUED`/`RUNNING`/`READY`/`FAILED` records. Queue messages contain tenant and export ids only. CSV uses RFC 4180 quoting; XLSX and PDF are generated by the worker. Object storage must be configured for successful completion. The generated OpenAPI document describes the request and response schemas; backend CI publishes it as a commit artifact, and the frontend consumes the pinned contract.

## Notifications (`/api/v1/notifications`)

The authenticated user's in-app inbox, delivery preferences, and Web Push subscriptions (deliverable 12, backend; complete). Every route is session-authenticated; self-service routes are scoped to the caller, and delivery failures require `settings:write` at tenant scope. Notification delivery jobs contain only tenant and notification ids; templates are rendered by the worker in the recipient's locale. See the operational setup and retry guidance in `docs/RUNBOOK.md`, “Notifications and Web Push.”

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `GET /notifications` | Authenticated | 200 `{ items, nextCursor }` | In-app notifications, newest first; optional `cursor` from the previous page. |
| `PATCH /notifications/:id/read` | Authenticated | 204 | Marks the caller's in-app notification read; 404 when it is not theirs. |
| `GET /notifications/preferences` | Authenticated | 200 preferences | Returns the caller's email/push preferences; an unset channel defaults to enabled. |
| `PATCH /notifications/preferences` | Authenticated | 200 preferences | `{ email?, push? }`; at least one boolean is required. |
| `GET /notifications/push/config` | Authenticated | 200 `{ enabled, publicKey }` | Exposes only the VAPID public key. |
| `PUT /notifications/push-subscriptions` | Authenticated | 204 | `{ endpoint, keys: { p256dh, auth }, userAgent? }`; endpoint must be HTTPS and cannot be registered to another account. |
| `DELETE /notifications/push-subscriptions` | Authenticated | 204 | `{ endpoint }`; removes only the caller's subscription. |
| `GET /notifications/admin/failures` | `settings:write` | 200 `{ items }` | Latest 50 failed email/push deliveries with safe error class and per-row attempts. |

In-app notifications are always retained regardless of channel preferences. Security/compliance notifications ignore email/push opt-outs. Email and Web Push use English or Hindi templates, with recipient locale and English fallback. External delivery retries five times with exponential backoff; final delivery errors persist as safe error classes, and a periodic recovery sweep requeues durable pending/failed rows. A Web Push endpoint returning 404/410 is removed. VAPID configuration is optional; when not configured, email and in-app delivery remain available and push subscription registration is refused.

## Leave (`/api/v1/leave`)

The `/leave` frontend uses the personal balances, own requests, pending reviews, request decisions, and leave type list and create endpoints below. Today reads the same personal balances endpoint for its leave summary.

Leave types, balances, requests, and the manager-to-HR approval chain (deliverable 10, backend). Design and choices are in `docs/DECISIONS.md`, "Leave - types, balances, requests, and the manager-to-HR approval chain (deliverable 10, backend)". Every route needs a verified session. `leave:read` always reaches the caller's own data and, for managers and above, the people in their scope; `leave:approve` reaches the requester of a pending request. Accrual and day recompute run in the worker every 15 minutes.

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `GET /leave/types` | `leave:read` | 200 `[type]` | Active types in name order. `?includeInactive=true` adds the deactivated ones after them. |
| `POST /leave/types` | `settings:write` (tenant) | 201 type | `{ name, code, accrual, accrualDays, allowHalfDay?, requiresHrApproval? }`. |
| `PATCH /leave/types/:typeId` | `settings:write` (tenant) | 200 type | Any create field; nothing to change is 400. |
| `DELETE /leave/types/:typeId` | `settings:write` (tenant) | 200 type | Deactivates; never deletes. 409 `leave-type-in-use` (with `requestCount`) or `leave-type-required`. |
| `POST /leave/requests` | `leave:read` (self) | 201 request | The caller's own request, PENDING at the MANAGER stage, days reserved against the balance. |
| `GET /leave/requests/mine` | `leave:read` | 200 page | Own requests, newest first. `?status` filters. |
| `GET /leave/requests/pending` | `leave:approve` | 200 page | PENDING requests of the people `leave:approve` reaches, own excluded, oldest first; each item adds `requester`. |
| `GET /leave/requests/:requestId` | `leave:read` | 200 request | Own, or someone else's when `leave:approve` reaches the requester (403 out-of-scope otherwise). |
| `POST /leave/requests/:requestId/cancel` | `leave:read` | 200 decision | Own PENDING request only. `{ note? }`. |
| `POST /leave/requests/:requestId/approve` | `leave:approve` | 200 decision | `{ note? }`. Advances or finishes the chain; a final approval re-checks overlaps, holidays, and the balance. |
| `POST /leave/requests/:requestId/reject` | `leave:approve` | 200 decision | `{ note? }`. |
| `GET /leave/balances/mine` | `leave:read` | 200 page | Own balances, newest year first. |
| `GET /leave/balances/:userId` | `leave:read` | 200 page | The user's balances, when `leave:read` reaches them (403 out-of-scope otherwise). |
| `POST /leave/balances/:userId/adjust` | `leave:approve` | 200 balance | `{ leaveTypeId, year, days, note? }`. A manual credit; audited in the same transaction, the note kept out of the log. |
| `GET /leave/calendar` | `leave:read` | 200 calendar | Approved dates and half-day parts of everyone `leave:read` reaches. `?from` and `?to` (defaults: 31 days either side of today). No types, no reasons. |

**Type.** `{ id, name, code, accrual, accrualDays, allowHalfDay, requiresHrApproval, active, createdAt, updatedAt }`. `name` is 1 to 100 characters and `code` is 1 to 20, each unique in the tenant ignoring case (409 `leave-type-name-taken` or `leave-type-code-taken`). `accrual` is `MONTHLY`, `YEARLY`, or `ON_JOIN`, with `accrualDays` from 0 to 100.

**Request.** `POST /leave/requests` takes `{ leaveTypeId, startDate, endDate?, startDayPart?, endDayPart?, reason? }`: day parts are `FULL`, `FIRST_HALF`, or `SECOND_HALF` (default `FULL`), `endDate` is inclusive and defaults to `startDate`, and `reason` is at most 500 characters, never stored in audit logs. The range starts today or later and stays inside the caller's active periods (400 `leave-range-invalid` or `leave-date-invalid`); a half day needs `allowHalfDay`; the type must be active (409 `leave-type-inactive`). Two open requests of one user cannot cover the same dates (409 `leave-open-overlap`). The days are reserved against the balance as soon as the request is PENDING; what does not fit is 409 `leave-balance-insufficient` with `availableDays` and `requestedDays`.

**The chain.** At the MANAGER stage, anyone whose `leave:approve` reaches the requester decides, never the requester (403 `self-approval-forbidden`). For a type with `requiresHrApproval`, a manager approval only advances the request to the HR stage; only HR Admin or Tenant Admin finishes it, and a non-HR approver at that stage gets 409 `leave-wrong-stage`. A final approval re-checks overlaps (409 `leave-overlap`, with the dates) and holidays (409 `leave-holiday-conflict`), because both can move while a request waits. The first decider wins under the row lock; a concurrent one gets 409 `leave-request-closed`. A final approval adds the days to the balance and writes a recompute request for the covered days in the same transaction; cancel and reject write their recompute without moving anything.

**Request shape.** `{ id, userId, leaveType, startDate, endDate, startDayPart, endDayPart, days, reason, status, stage, decidedById, decidedAt, decisionNote, createdAt, updatedAt }`, with `status` in `PENDING`, `APPROVED`, `REJECTED`, `CANCELLED`, `stage` in `MANAGER` or `HR`, and `leaveType` as `{ code, name, active }` or `null` when the type was removed. A pending-list item is `{ request, requester }`, where the requester is `{ id, name, employeeCode, managerId }`; a decision response is `{ request }`.

**Balance.** `{ userId, leaveTypeId, year, balanceDays, usedDays, availableDays, creditedDays, manualDays, leaveType }`, with `balanceDays = creditedDays + manualDays` (a database CHECK) and `availableDays = balanceDays - usedDays`. An adjustment moves `manualDays` only.

**Calendar.** `{ from, to, users: [{ userId, leaves: [{ id, startDate, endDate, startDayPart, endDayPart }] }] }`.

- The team calendar shows approved leave only, with dates and half-day parts, never the type or the reason (the "Leave calendar privacy" rule, 2026-12-03).
- A day becomes `LEAVE` in the attendance day statuses only while a full day of approved leave covers it; a half-day end is not a full-leave day.
- Accrual is computed lazily when a balance is read and swept by the worker every 15 minutes for the current year and the year the user joined: `ON_JOIN` credits once in the join year, `YEARLY` at the year start, `MONTHLY` per elapsed month, idempotent against the stored `creditedDays`.
- Types, balances, and requests are changed, never deleted: `DELETE` is revoked from the app role on the three tables.

## Timesheets (`/api/v1/time-entries`, `/api/v1/timesheets`)

The `/timesheets` frontend uses the week, time entry, submission, and approval endpoints below. It submits the Monday of the selected week in the JSON body, including when the employee is viewing an earlier week.

Daily time entries, the ISO week, and the approval chain (deliverable 11, backend). Design and choices are in `docs/DECISIONS.md`, "Timesheets - daily entries, the ISO week, and the approval chain (deliverable 11, backend)". Every route needs a verified session. `timesheets:read` reaches the caller's own entries and, for managers and above, the people in their scope; `timesheets:approve` reaches the requester of a submitted week. A week is the ISO week, Monday through Sunday, named by its Monday (`YYYY-MM-DD`).

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `POST /time-entries` | `timesheets:read` (self) | 201 entry | The caller's new DRAFT entry. `{ workDate, taskId?, minutes, note? }`. 400 `timesheet-date-invalid` for a day after today, 400 `timesheet-task-invalid` for an unknown or archived task, 409 `timesheet-day-entry-exists` for a second entry for the day. |
| `PATCH /time-entries/:entryId` | `timesheets:read` (self) | 200 entry | The owner's still-open entry (draft or rejected). `{ minutes?, taskId?, note? }`. 403 `timesheet-not-own` for someone else's; 409 `timesheet-entry-locked` when it is submitted or approved. |
| `DELETE /time-entries/:entryId` | `timesheets:read` (self) | 204 | Removes the owner's still-open entry. 403 `timesheet-not-own`; 409 `timesheet-entry-locked` when it is submitted or approved. |
| `GET /timesheets/week` | `timesheets:read` | 200 week | The caller's week, with the per-day overrun warning against the tenant tolerance. `?week` (the Monday) defaults to the current week. |
| `POST /timesheets/submit` | `timesheets:read` (self) | 200 decision | The owner submits their week: every DRAFT and REJECTED entry moves to SUBMITTED. Body `{ week? }`; any supplied calendar date selects its containing ISO week Monday. 404 `timesheet-week-empty` when there is nothing to submit. |
| `GET /timesheets/pending` | `timesheets:approve` | 200 page | SUBMITTED entries of the people `timesheets:approve` reaches, own excluded, oldest first. Each item is `{ entry, requester }`. |
| `GET /timesheets/utilization` | `timesheets:read` | 200 utilization | Approved minutes per user and task, for everyone `timesheets:read` reaches, in `?from` to `?to` (defaults: start of the current month to today). 400 when `from` is after `to`. |
| `POST /timesheets/:userId/approve` | `timesheets:approve` covering the user | 200 decision | The user's SUBMITTED week moves to APPROVED. `{ week? }`. 403 `timesheet-self-approval-forbidden` for own week, 403 `out-of-scope` for a user out of reach, 409 `timesheet-entry-not-submitted` when already decided or not submitted. |
| `POST /timesheets/:userId/reject` | `timesheets:approve` covering the user | 200 decision | The user's SUBMITTED week is sent back to REJECTED. Same body and errors as approve. |
| `GET /timesheets/settings` | `timesheets:read` | 200 settings | The tenant's effective `{ workLogToleranceMinutes }`. |
| `PATCH /timesheets/settings` | `settings:write` (tenant) | 200 settings | Sets `{ workLogToleranceMinutes }` (0 to 480). 400 when the field is absent; 403 `out-of-scope` without tenant scope. |

**Entry.** `{ id, workDate, taskId, task, minutes, note, status, submittedAt, approvedById, approvedAt, createdAt, updatedAt }`, with `status` in `DRAFT`, `SUBMITTED`, `APPROVED`, `REJECTED`, and `task` as `{ id, title }` or `null`. `minutes` is a whole number from 1 to 1440; `note` is at most 500 characters, shown to the owner and approvers, never stored in the audit log.

**Week.** `{ week, entries, days, totalMinutes, overruns }`. `days` is one row per day of the week that has a logged entry or a worked time: `{ date, loggedMinutes, workedMinutes, toleranceMinutes, exceeds }`. `overruns` lists the days whose `exceeds` is true. `exceeds` is true when the logged minutes exceed the attended worked minutes by more than the tenant tolerance; a day with no attended work never warns. It is a warning, never a block.

**Decision.** `{ week, status, entryCount, minutesTotal }`, with `status` `SUBMITTED` from submit, `APPROVED`, or `REJECTED` from a decision.

**Utilization.** `{ from, to, users }`. Each user is `{ userId, name, totalMinutes, byTask }`, where `byTask` is `[{ taskId, task, minutes }]` (largest first) and `task` is `{ id, title }` or `null`. Only APPROVED minutes count.

- The owner's entry and week are written under `timesheets:read` on the caller's own data; a decision needs `timesheets:approve` reaching the requester. A row lock plus a conditional update make the first decider win; a concurrent one gets 409 `timesheet-entry-not-submitted`.
- Nobody decides their own week (403 `timesheet-self-approval-forbidden`, the 2026-12-03 "No self-approval" rule); a submitted week that the owner edited and resubmitted goes through the same path.
- The tolerance is a tenant setting, default 30 and 0 to 480, read back effective from `settings.timesheets.workLogToleranceMinutes` and written under `settings:write` at tenant scope; an unknown, out-of-range, or missing value falls back to the default.
- Every state change writes an audit entry in the same transaction, with ids, enums, numbers, and dates only: `time_entry.created`, `time_entry.updated`, `time_entry.deleted`, `timesheet_week.submitted`, `timesheet_week.approved`, `timesheet_week.rejected`, and `timesheet_settings.updated`, never the note.

## Users (`/api/v1/users`)

All routes need a verified session. Every change writes an audit row in the same transaction, with name, email, and phone shown as `[redacted]` and a `changed` list. There is no hard delete. Routes with a fixed path (`directory`, `me`, `import`) are matched before `/:userId`.

| Method and path | Permission | Success | Notes |
|---|---|---|---|
| `GET /` | `users:read` | 200 `{ items, nextCursor }` | Ordered by name. `?limit`, `?cursor`, `?status`, `?siteId`, `?teamId`, `?departmentId`, `?managerId`, `?q` (name or employee code; email only for users you see in full). Each item is a full or limited view (`view`). |
| `GET /:userId` | `users:read` covering the user | 200 user | Full view if your `users:write` reaches the user, otherwise limited. |
| `POST /` | `users:write` covering the placement | 201 full user | `{ email, name, employeeCode?, phone?, locale?, timezone?, siteId?, departmentId?, teamId?, managerId? }`. Creates an `INVITED` user with the Employee role at `SELF` and queues an invitation email (expires in 7 days). |
| `PATCH /:userId` | `users:write` covering the user and any new placement | 200 full user | Any of the create fields; `null` clears an optional one. Status and roles are not editable here (400). Changing email or phone is refused (403) if the user holds an account-administration permission you lack. |
| `POST /:userId/deactivate` | `users:write` covering the user | 200 full user | `{ reassignReportsTo?, reassignTeamsTo? }`. Revokes all sessions and unused codes. `reassignReportsTo` takes the user's active and invited direct reports; `reassignTeamsTo` takes the live teams they manage and needs `org:write` covering each team. Both must name an `ACTIVE` user in your tenant other than the user (400 on the field otherwise). 409 `last-tenant-admin`, `cannot-deactivate-self`, `user-not-active`, `user-has-reports` (with `reportCount`, and `teams` when teams also block), `user-manages-teams` (with `teams: [{ id, name }]`). |
| `POST /:userId/reactivate` | `users:write` covering the user | 200 full user | `ACTIVE` if the user ever set a password, else `INVITED` with a new invitation. 409 `user-not-deactivated`, `user-placement-inactive` (with `fields`). |
| `POST /:userId/invitation` | `users:write` covering the user | 202 `{ invitationExpiresAt }` | Resends the invitation with a fresh 7-day expiry. 3 per hour per user (429 `too-many-attempts`). 409 `user-not-invited`. |
| `GET /directory` | any signed-in user | 200 `{ items: [{ id, name }], nextCursor }` | Active people in your tenant, ordered by name. Invited and deactivated users are left out. `?q` matches the name only. |
| `GET /me/context` | any signed-in user | 200 `{ site, team, managerName, geofences }` | Your own live site (`id, name, address, timezone`), team (`id, name`), your manager's name, and the site's active geofences (`id, name, center: { lat, lng }, radiusM`). `Cache-Control: no-store`. |
| `PATCH /me` | any signed-in user | 200 `{ id, name, email, phone, locale, timezone }` | Only `name`, `phone`, `locale`, `timezone`. Any other field is 400. |
| `GET /import/template` | `users:write` | 200 `text/csv` | The header row, UTF-8 with a BOM. |
| `POST /import/dry-run` | `users:write` | 200 `{ planId, planExpiresAt, fileSha256, rowCount, errors, plan }` | Multipart, field `file`. Nothing is created. `errors` is `[{ row, column, message }]` (`row` is the CSV line, the header is line 1). `planId` is set only when there are no errors, and lasts 30 minutes. |
| `POST /import/apply` | `users:write` | 201 `{ planId, createdCount, userIds }` | Multipart, fields `file` and `planId`. The file must be byte-identical to the dry run's. Only the user who ran the dry run can apply it, once, within 30 minutes. Every row is validated again; all rows or none. Invitations are queued before the response and sent by the worker. |
| `POST /import/error-report` | `users:write` | 200 `text/csv` | Multipart, field `file`. The rows with errors, as uploaded, plus `row` and `errors` columns. Cells starting with `=`, `+`, `-`, `@`, tab, or carriage return get a leading `'`. |

**Shift assignments.** The People list returns `currentShift` (id, name, startMinute and endMinute) for full profiles within attendance read scope. Null means unassigned on the server's current work date in the site timezone, falling back to the tenant timezone. The optional `shift` filter accepts a shift UUID or `unassigned` with the same scope, before pagination. Create and update accept optional paired `shiftId` and `effectiveFrom` (YYYY-MM-DD) with attendance configuration permission covering the employee. Changes are atomic with the profile. When replacing an ongoing assignment, choose a future date. The prior period ends the day before and later periods remain intact. A conflicting start returns 409.

**Views.** Limited: `{ view: "limited", id, name, employeeCode, status, site, team }`, where `site` and `team` are `{ id, name }` or `null`. Full adds `email, phone, locale, timezone, department, manager, hasPassword, locked, mfaEnabled, consentVersion, consentAt, invitationExpiresAt, createdAt, updatedAt`. A deactivated unit shows as `null`.

**Import file.** UTF-8 (a BOM is allowed), RFC 4180 quoting, at most 2 MB and 1000 rows, and this exact header: `email,name,employeeCode,phone,site,department,team,manager,locale,timezone,shift,effectiveFrom`. The previous ten-column template remains valid. Leave both new columns empty or supply a live shift name or UUID and a YYYY-MM-DD first work date. The dry run previews the shift and date. `site`, `department`, and `team` take an id or a name (any case). `manager` takes an email, employee code, or name. A name or code that matches more than one is an error. A malformed file, a wrong header, the wrong encoding or type, no rows, or too many rows is 400 `validation-failed` on the `file` field. Over 2 MB is 413 `import-file-too-large`.

Errors: 400 `validation-failed` for invalid fields, unknown or deactivated units, and a manager who is not active, is the user, or reports to the user (`managerId`); 403 `out-of-scope` for a user or placement outside your scope; 409 `email-taken`, `employee-code-taken`, `phone-taken` (with `field`); 409 `import-plan-used`, `import-plan-expired`, `import-file-mismatch`, `import-plan-stale` (with `rowErrors`); 404 `not-found` for another actor's or tenant's plan.

**`rowErrors`.** A 409 `import-plan-stale` means the file was valid at the dry run but no longer is, for example a site was closed, a manager deactivated, or an email, phone, or employee code taken since. The Problem Details body carries `rowErrors: [{ row, column, message }]`, the same shape as the dry run's `errors`: `row` is the CSV line (the header is line 1), `column` is the header name (`email`, `site`, `manager`, and so on), and `message` is English text for display. Nothing was created. Fix the file, run the dry run again, and apply the new plan. It is not called `errors`, because `errors` in every Problem Details body is reserved for field validation errors (`[{ field, messages }]`).

**Invitation link (frontend route required).** The invitation email links to `new URL('/t/<slug>/login', APP_BASE_URL)`, for example `https://app.example.com/t/acme/login`. `<slug>` is the tenant slug (Section 8.1 path-based sign-in). `APP_BASE_URL` must be the frontend origin with no path, because a path in it is replaced. The frontend must serve `/t/[slug]/login`: the tenant's sign-in page, with the "Forgot password" link that leads an invited user to set their first password (`POST /auth/password-reset/request` and `/confirm`, with the slug). The route does not exist in the frontend yet. It belongs to the frontend sign-in work, and invitation links fail with a 404 until it ships.
