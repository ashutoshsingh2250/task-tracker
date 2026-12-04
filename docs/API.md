# API Reference Notes

The OpenAPI document is the reference for every endpoint, request, and response. This file covers what it does not show. Conventions are defined in `PROJECT_SPEC.md` Section 9.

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
| `GET /session` | verified | 200 `{ userId, tenantId, sessionId }` | |
| `POST /password-reset/request` | public | 202, empty | Same response whether the account exists or not. |
| `POST /password-reset/confirm` | public | 204 | Every wrong or expired code is 400 `invalid-otp`. Revokes all sessions. |
| `POST /consent` | verified | 204 | Records `consentVersion` and `consentAt`. |
| `POST /mfa/enroll` | verified | 200 `{ secret, otpauthUri }` | 409 `mfa-state` if MFA is already on. |
| `POST /mfa/confirm` | verified | 200 `{ recoveryCodes }` | Recovery codes are shown only here. |
| `POST /mfa/verify` | MFA pending | 204 | Exactly one of `code` or `recoveryCode`. |
| `GET /me` | verified | 200 `{ userId, tenantId, name, email, permissions, grants }` | For UI hints only. `grants` lists each role with its scope and permissions. |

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
