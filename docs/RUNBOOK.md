
## Audit exports

Audit exports use the `audit-exports` BullMQ queue and the shared S3-compatible export storage. Keep both the API and worker running, and configure the same storage settings as report exports. Jobs contain tenant and export IDs only; the worker reads the persisted filter snapshot, caps output at 250,000 rows, and writes tenant-prefixed CSV objects. Signed download URLs are valid for 15 minutes and should be treated as sensitive.

Queued requests are durable in `audit_exports`; the worker recovery scheduler scans active tenants once a minute and re-enqueues queued rows if Redis was unavailable. For a delayed export, check queue health and the row's `status`, `updatedAt`, and safe `error` class under the owning tenant context. Do not manually update or delete export rows: lifecycle changes go through `audit_export_transition`. Do not log CSV contents or signed URLs. See `docs/API.md`, “Audit log and per-tenant exports.”
