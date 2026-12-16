# Task Tracker 2.0 — Workline

The owner chose white working surfaces, indigo actions, deep navy navigation, outline icons and compact tables. Make the product recognizable by its representation of time, work and decisions. Give mobile employees and desktop managers equal priority. Retain the Task Tracker name by default. Workline names this design direction.

## Authority and boundaries

Read [DESIGN.md](../DESIGN.md) as required by the project. For this redesign the owner's new direction replaces conflicting Shift Ledger palette, typography, icon, radius, layout and decorative treatment rules. Keep the original document intact. Retain its interaction, slide, privacy, motion, plain language and accessibility requirements. Use CSS tokens and Tailwind. Preserve existing business rules, HTTP contracts, tenant isolation, authentication, offline behavior and navigation URLs. No public signup or new backend features. Keep Tasks 1–15 accepted. Track PWA, localization, deployment and pilot acceptance separately.

## Composition

Use [brand guidance](BRAND-IDENTITY.md) and the [reference sheet](references/workline.html). Show time along a horizontal line with actual events. Translate that motif into a short vertical sequence for approval and onboarding steps. A selected row has an inset stroke. Align dates, durations and quantities. Show meaningful work where it occurs. Avoid repetitive dashboards.

## Delivery sequence

| Stage | Assignments | Review focus |
|---|---|---|
| A | FE-00–02 | Existing behavior, brand, reusable controls |
| B | FE-03–05 | Navigation, sign-in and Today as the visual reference |
| C | FE-06–08 | List, Kanban, calendar and collaboration |
| D | FE-09–11 | Leave, weekly hours and management decisions |
| E | FE-12–13 | Reporting and communication |
| F | FE-14–20 | Administration, security and tenant setup |
| G | FE-21–23 | Bilingual quality, accessibility and release evidence |

Review visual comparisons after FE-01, 03, 05, 08, 14, 20 and 23. Resolve reference-screen defects before propagating them. Luna implements and verifies individual assignments. The owner or a reviewing model can inspect milestone evidence. Owner review is recorded independently from CI.

## Known starting points

The initial review used mocked browser data on Today, Tasks, Leave, Timesheets, Admin and tenant login. Repeat it at FE-00 with representative data. The observed empty timeline, repeated attendance messages, unaligned task filters, repeated timesheet buttons, sparse admin links and hard-coded Pune login copy each have an assigned fix. At frontend 7e423d6 the Hindi resource contained 47 lines with runs of question marks and the locale resolver selected English. Earlier automated passes did not detect this. Verify the active notifications import before touching the old preview. Check pagination and half-day semantics in Leave against the actual backend.

## Assignment index

- [FE-00 — Visual baseline](assignments/FE-00-visual-baseline.md) — All routes
- [FE-01 — Brand and tokens](assignments/FE-01-brand-and-tokens.md) — All layouts
- [FE-02 — Shared controls](assignments/FE-02-shared-controls.md) — Shared UI
- [FE-03 — Application shell](assignments/FE-03-application-shell.md) — / /more and authenticated layout
- [FE-04 — Authentication](assignments/FE-04-authentication.md) — /t/[slug]/login, /login/reset and /login/mfa under the tenant prefix, /t/[slug]/consent
- [FE-05 — Today](assignments/FE-05-today.md) — /today /offline-today
- [FE-06 — Task list](assignments/FE-06-task-list.md) — /tasks
- [FE-07 — Board and calendar](assignments/FE-07-board-and-calendar.md) — /tasks/board /tasks/calendar
- [FE-08 — Task editor and collaboration](assignments/FE-08-task-editor-and-collaboration.md) — /tasks/new /tasks/[taskId] /tasks/archived/[taskId]
- [FE-09 — Leave](assignments/FE-09-leave.md) — /leave
- [FE-10 — Weekly timesheets](assignments/FE-10-weekly-timesheets.md) — /timesheets
- [FE-11 — Team attendance](assignments/FE-11-team-attendance.md) — /team
- [FE-12 — Reports](assignments/FE-12-reports.md) — /reports
- [FE-13 — Notifications](assignments/FE-13-notifications.md) — /notifications
- [FE-14 — Admin navigation](assignments/FE-14-admin-navigation.md) — /admin and admin subroutes
- [FE-15 — People](assignments/FE-15-people.md) — /admin/users
- [FE-16 — Organization](assignments/FE-16-organization.md) — /admin/org
- [FE-17 — Attendance settings](assignments/FE-17-attendance-settings.md) — /admin/settings /admin/shifts /admin/holidays
- [FE-18 — Workspace configuration](assignments/FE-18-workspace-configuration.md) — /admin/settings /admin/task-statuses /admin/roles
- [FE-19 — Audit and account security](assignments/FE-19-audit-and-account-security.md) — /admin/audit /security/mfa
- [FE-20 — Tenant onboarding](assignments/FE-20-tenant-onboarding.md) — /operator /today and invitation entry
- [FE-21 — Language support](assignments/FE-21-language-support.md) — All pages including sign-in and offline fallback
- [FE-22 — Responsive and accessibility review](assignments/FE-22-responsive-and-accessibility-review.md) — All routes
- [FE-23 — Final regression](assignments/FE-23-final-regression.md) — All routes

[Progress and evidence](PROGRESS.md) · [Execution instructions](LUNA-INSTRUCTIONS.md) · [Quality gates](VISUAL-QA.md)
