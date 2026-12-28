# Phase 1 frontend polish — agent handoff

**Last updated 2026-12-28 · Batches through B2.1 shipped · B2.2 blocked · Pilot acceptance open**

## Resume here

Resume **B2.2** after resolving the two-attempt stop on native search placeholder line height. Local drafts in app/globals.css, components/workspaces/roles-admin-screen.tsx and tests/e2e/smoke.spec.ts include a failing computed-style test. Decide between checking native placeholder geometry visually with size and weight assertions, or a separate visual hint with explicit line height. Do not repeat the CSS attempts. Keep unrelated working tree changes separate.

Work from the root repository for docs and the separate `task-tracker-frontend/` repository for UI changes. Paths below are frontend-relative unless marked otherwise. Follow root and frontend agent instructions. Check both working trees before editing. Earlier unrelated work included Reports permissions, translations, pagination, tests and root docs changes. Preserve any remaining edits and stage only your own changes.

The root [phase tracker](PHASES.md) governs acceptance. Read the relevant row and preceding dependencies, then [design sections 3, 6, 8 and 9](DESIGN.md), relevant spec and decision entries. The original detailed plan may also be available locally one directory above the root as `Task-Tracker-Phase-1-UI-Plan.md`. This checklist can be used independently.

## Updating this file

1. On each completed subtask, update its checkbox and the next action above immediately. Split large items into smaller checkboxes when needed. Leave partially verified work open and describe what passed.
2. Append a dated log row with the subtask ID, scope, evidence, remaining gap or blocker and next step. Add the frontend commit and CI link when available. Keep earlier evidence intact.
3. Update the status line when progress changes. Distinguish local checks, pushed work, green main CI and owner acceptance. Record deliverable changes separately in the phase tracker.
4. Commit handoff updates in the root repo. Follow the main-only push and CI workflow for each affected repo. Never record credentials, customer data or private test inputs.

## Batch 1 — shipped baseline

- [x] B1.1 Shared page header, title baseline, typography tokens, one local Back to Admin link and consistent section switches. Global navigation retained.
- [x] B1.2 Shared icon buttons, translated tooltips, search and clear controls, filter and previous/next icons on initial screens. Bounded Tasks and People search.
- [x] B1.3 Handle-origin punch drag, cancellation reset, keyboard confirmation, dialog title clearance, removal of obstructing sticky task actions and Escape focus restoration.
- [x] B1.4 Initial English and Hindi inline validation for constrained inputs and task recurrence. Reveal collapsed fields and focus the first invalid input.
- [x] B1.5 Initial screen changes across Today, Tasks, Leave, Timesheets, Reports and Admin. Full state coverage remains below.

Key files include `app/globals.css`, `components/page-surface.tsx`, `components/app-shell.tsx`, `components/admin-local-nav.tsx`, `components/button.tsx`, `components/action-icon.tsx`, `components/icons.ts`, `components/slide-track.tsx`, `components/work-dialog.tsx` and `components/validated-input.tsx`.

## Batch 2 — shared components

- [x] B2.1a Roles search and person widths, query clearing and keyboard focus.
- [x] B2.1 Roles and task dialog field limits. Check both rail states, long selected values, native pickers and narrow dialogs.
- [ ] B2.2 **Blocked** Audit computed fonts for all roles, including placeholders, badges, tabs, alerts, tooltips and tables. Remove remaining one-off overrides. Verify Hindi marks and mixed-script wrapping after fonts load.
- [ ] B2.3 Unify dropdowns, checkboxes, switches, radios, date pickers, file inputs and pagination. Inspect `components/form-controls.tsx` and `components/choice-controls.tsx`. Check existing pagination work before editing.
- [ ] B2.4 Complete icon and hover coverage, accessible names, focus rings, Escape behavior and disabled or busy geometry. Keep consequential verbs and Load more visible.
- [ ] B2.5 Remove redundant dividers. Standardize loading, empty, error, retry and success feedback.

### Shared visual targets

Use CSS tokens and rem units. Values below assume a 16 px root. Use Manrope for display, Inter for body and Noto Sans Devanagari for Hindi. Keep Hindi tracking neutral.

| Role | Size / line height | Weight |
|---|---|---|
| Page title | 28 / 36 | 700 |
| Section or dialog title | 20 / 28 | 600 |
| Subsection | 18 / 24 | 600 |
| Record title | 16 / 24 | 600 |
| Body and field value | 16 / 24 | 400 |
| Label, column heading, button, tab and navigation | 14 / 20 | 600 |
| Description, hint, error and dense row | 14 / 20 | 400 |
| Metadata and badges | 12 / 18 | 500 |

Use a 24 px content inset at the top, 24 px section spacing, 16 px field gaps and 8 px label gaps. Match equivalent edges within 1 CSS px. Use one 2 px header rule, space between ordinary sections and 1 px separators only where dense rows need them. Preserve focus, selection and status indicators.

Target at least 44 × 44 px for actions. Use Lucide icons with 1.75 stroke, 24 px standalone, 20 px navigation and 16 px beside text. Use the smaller of available space and the field cap. Allow 160 px for short numbers, 192 for date or time, 256 for short selects, 320 for timestamps or coordinates, 384 for search, names and timezone, 448 for identifiers and passwords, 512 for task titles and 680 for notes. Keep wide tables locally scrollable.

## Batch 3 — validation and recovery

- [ ] B3.1 Audit required and whitespace-only values, lengths, numeric bounds and steps, email, phone, identifiers and file limits against the existing contract.
- [ ] B3.2 Validate related dates, shift duration, breaks, flexible windows and conditional fields. Test boundaries and corrected values.
- [ ] B3.3 Link localized errors to fields, reveal the first error and keep it visible with its input above keyboards and footers. Preserve drafts after server failures.
- [ ] B3.4 Prevent duplicate actions on click, key repeat or touch. Verify cancellation, retry and pending recovery. Server retains authority over attendance, time, permissions and geofences.

## Batch 4 — remaining screen reviews

Check each row after reviewing screenshots and negative cases. These are follow-up reviews even where shared fixes already landed.

- [ ] B4.1 Today and offline Today — punch cancellation, location and camera failures, offline queue, retry and sync.
- [ ] B4.2 Task list, board and calendar — long records, advanced filters, column movement, scrolling and dense dates.
- [ ] B4.3 Task creation, detail and restore — recurrence, scheduling, comments, attachments, subtasks, nested dialogs and failed restore.
- [ ] B4.4 Leave and leave administration — calendar, approvals, conditional inputs, balances and leave types.
- [ ] B4.5 Timesheets and Team — week controls, review, exceptional entries, attendance register and corrections.
- [ ] B4.6 Reports and Notifications — filter sheets, schedules, exports, long messages and preferences.
- [ ] B4.7 Login, reset, invitation, MFA, security and both consent routes — password reveal, autofill, recovery codes and long copy.
- [ ] B4.8 Admin home, setup, workspace settings, sites, geofences and attendance policy — navigation, map sizing and conditional forms.
- [ ] B4.9 People, Organization and Roles — CSV import, invitations, confirmations, hierarchy and permission controls.
- [ ] B4.10 Shifts, Holidays, Task statuses and Audit — flexible scheduling, assignment, inline editing, deletion, reordering, filters and history.
- [ ] B4.11 Operator console — dedicated loopback review using the root runbook. Keep operator credentials private.

## Batches 5 and 6 — verification and release

- [ ] B5.1 Test hover, focus, pressed, selected, disabled, read-only, busy, valid, invalid and recovery states. Exercise keyboard, paste, autofill, touch and interrupted input.
- [ ] B5.2 Check loading, empty, populated, long and missing data, denied access, expired session, offline and retry. Test both languages in both themes.
- [ ] B5.3 Check widths 360, 390, 768, 820, 1024, 1280, 1440, 1920 and 2560 px and both sides of breakpoints. Include landscape, rotation, short heights, safe areas, open keyboards, 125% scaling and 200% zoom.
- [ ] B5.4 Test Chromium, Firefox, WebKit, physical Android, iOS, tablet and installed PWA. Check screen reader, reduced motion, contrast, scroll and drag responsiveness. Measure the plan's Android 4G targets of FCP under 2.5 s, punch INP under 200 ms and initial gzipped JS under 250 KB.
- [ ] B6.1 Commit repeatable screenshot and geometry tests for alignment, visible hit areas, focus, dialog clearance and overflow. Add a scoped single-return-link regression for all eight nested Admin routes, keyboard activation, direct loads, permissions and active global navigation.
- [ ] B6.2 Run lint, typecheck, unit tests, build, API pin verification, full Playwright suite, production PWA checks and diff checks per [root runbook](RUNBOOK.md). Record exceptions and green main CI before marking shipped. Keep owner acceptance separate.

## Progress log

| Date | Subtask | Outcome and evidence | Remaining work |
|---|---|---|---|
| 2026-12-28 | B1.1–B1.5 | Frontend `46bfc60` and `58d9bce`, [green main CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52240962041). 151 unit tests passed locally. Desktop and mobile popup focus tests passed after fixing tooltip Escape handling. Root tracking commit `cc37675`. | B2.1 next. Pilot acceptance open. |
| 2026-12-28 | B1.5 | 704 mocked Chromium samples across 32 screens and 11 widths from 320 to 1920 px, English/light and Hindi/dark. No page overflow detected. Each nested Admin page had one local return link. Task detail overlap flags involved a hidden editor. Open editor clearance measured 36 px at 360 and 1440 px. | Temporary measurements only. Operator, other theme combinations, full state coverage and permanent browser checks remain open. |
| 2026-12-28 | B2.1a | Shared Roles search and paired person field. Before fix 514 px client width at 1440. Four Chromium cases passed at 360 and 1440 in English/light and Hindi/dark including both rail modes on desktop. Inspected mobile Hindi and desktop English screenshots. | Remaining B2.1 controls next. Gates and CI passed below. |
| 2026-12-28 | B2.1 | Shared limits now apply in dialogs. Selected person wraps in assignment heading. Four Roles tests passed with mixed-script name, filtered request and selection reset. Two task popup cases passed for native timestamp width, overflow and Escape focus. | B2.2 next. Other browsers and device pickers remain in B5.4. |
| 2026-12-28 | B2.2 | Local typography token and permission badge draft. Chromium measured expected title, section, label, field and clear button metrics in English. Native search placeholder measured 16 px, 400, line height normal despite explicit body font then important line height. Removed ineffective override. | Two-attempt stop. Resolve native placeholder verification before continuing typography, then B2.3. Batches 3–6 remain open. |
| 2026-12-28 | B2.1 release | Frontend `45df553` passed local lint, typecheck, unit tests, API pin, build and diff checks. [Green main CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52250840034) includes full Chromium suite and image push. | B2.2 local draft excluded. Owner acceptance open. |
