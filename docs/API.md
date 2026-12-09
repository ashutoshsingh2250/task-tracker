
## Audit log and per-tenant exports (backend, deliverable 14)

Routes require `audit:read`, which is currently granted to Tenant Admin at tenant scope. Other grants, including narrower custom grants, are denied because audit events span entities without a consistent scope mapping. All responses are `Cache-Control: no-store`.

| Method and path | Success | Notes |
|---|---|---|
| `GET /api/v1/audit-logs` | 200 `{ items, nextCursor }` | Newest first; `?limit` 1–100 (default 50), opaque `?cursor`, and optional `from`, `to` (`YYYY-MM-DD`, inclusive UTC dates; maximum 366 days), `actorId`, `actorType`, `action`, `entityType`, and `entityId`. IDs are decimal strings. |
| `POST /api/v1/audit-logs/exports` | 201 `{ id, status: "QUEUED" }` | Optional same filters; requests a CSV snapshot through the current server time. Request is recorded as `audit.export_requested`. |
| `GET /api/v1/audit-logs/exports` | 200 list | Lists the caller’s most recent 100 exports. |
| `GET /api/v1/audit-logs/exports/:exportId` | 200 status | Caller-only; `READY` includes a signed URL valid for 15 minutes. |

Audit snapshots must contain only safe values; never store passwords, tokens, codes, hashes, free-text reasons/comments, coordinates, or other sensitive data. Exports use RFC 4180 CSV, escape spreadsheet formula prefixes, and are limited to 250,000 audit rows. Export jobs run on the `audit-exports` worker queue and store files under tenant-prefixed object keys. A failed export exposes only a safe error class.
