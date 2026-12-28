# Phase 1 frontend polish — agent handoff

**Last updated 2026-12-28 · Batch 2 shipped · Frontend main green through 68fa48d, device checks open · Pilot acceptance open**

## Resume here

Continue **B5.4** on physical devices. No Android or iOS device was detected locally. Keep real-device performance, software keyboard, installed PWA, screen reader and owner acceptance open. Desktop browser evidence is below. Preserve the unrelated pagination and Reports edits.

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
- [x] B2.2 Audit computed fonts for all roles, including placeholders, badges, tabs, alerts, tooltips and tables. Remove remaining one-off overrides. Verify Hindi marks and mixed-script wrapping after fonts load.
- [x] B2.3 Unify dropdowns, checkboxes, switches, radios, date pickers, file inputs and pagination. Inspect `components/form-controls.tsx` and `components/choice-controls.tsx`. Check existing pagination work before editing.
- [x] B2.4 Complete icon and hover coverage, accessible names, focus rings, Escape behavior and disabled or busy geometry. Keep consequential verbs and Load more visible.
- [x] B2.5 Remove redundant dividers. Standardize loading, empty, error, retry and success feedback.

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

- [x] B3.1a Required text, role name and international phone checks with hint retention.
- [x] B3.1b CSV size boundary and corrected upload.
- [ ] B3.1 Audit required and whitespace-only values, lengths, numeric bounds and steps, email, phone, identifiers and file limits against the existing contract.
- [x] B3.2a Task ordering and shift break, duration and window checks.
- [ ] B3.2 Validate related dates, shift duration, breaks, flexible windows and conditional fields. Test boundaries and corrected values.
- [x] B3.3a Accessible errors, first field focus and shift draft after failure.
- [ ] B3.3 Link localized errors to fields, reveal the first error and keep it visible with its input above keyboards and footers. Preserve drafts after server failures.
- [x] B3.4a Duplicate shift submission and retry.
- [ ] B3.4 Prevent duplicate actions on click, key repeat or touch. Verify cancellation, retry and pending recovery. Server retains authority over attendance, time, permissions and geofences.

## Batch 4 — remaining screen reviews

Check each row after reviewing screenshots and negative cases. These are follow-up reviews even where shared fixes already landed.

- [x] B4.1 Today and offline Today — punch cancellation, location and camera failures, offline queue, retry and sync.
- [x] B4.2 Task list, board and calendar — long records, advanced filters, column movement, scrolling and dense dates.
- [x] B4.3a Task detail, create, collaboration and restore conflict.
- [x] B4.3 Task creation, detail and restore — recurrence, scheduling, comments, attachments, subtasks, nested dialogs and failed restore.
- [x] B4.4 Leave and leave administration — calendar, approvals, conditional inputs, balances and leave types.
- [x] B4.5 Timesheets and Team — week controls, review, exceptional entries, attendance register and corrections.
- [x] B4.6 Reports and Notifications — filter sheets, schedules, exports, long messages and preferences.
- [x] B4.7 Login, reset, invitation, MFA, security and both consent routes — password reveal, autofill, recovery codes and long copy.
- [x] B4.8 Admin home, setup, workspace settings, sites, geofences and attendance policy — navigation, map sizing and conditional forms.
- [x] B4.9 People, Organization and Roles — CSV import, invitations, confirmations, hierarchy and permission controls.
- [x] B4.10 Shifts, Holidays, Task statuses and Audit — flexible scheduling, assignment, inline editing, deletion, reordering, filters and history.
- [x] B4.11a Operator loopback UI and mocked provisioning.
- [ ] B4.11 Operator console — dedicated loopback review using the root runbook. Keep operator credentials private.

## Batches 5 and 6 — verification and release

- [x] B5.1a Touch, reveal, repeat submit and input geometry regression.
- [ ] B5.1 Test hover, focus, pressed, selected, disabled, read-only, busy, valid, invalid and recovery states. Exercise keyboard, paste, autofill, touch and interrupted input.
- [x] B5.2a Denied access matrix and populated or empty screen samples.
- [ ] B5.2 Check loading, empty, populated, long and missing data, denied access, expired session, offline and retry. Test both languages in both themes.
- [x] B5.3a Desktop browser viewport sweep across both themes and languages.
- [ ] B5.3 Check widths 360, 390, 768, 820, 1024, 1280, 1440, 1920 and 2560 px and both sides of breakpoints. Include landscape, rotation, short heights, safe areas, open keyboards, 125% scaling and 200% zoom.
- [x] B5.4a Browser engine checks and simulated 4G sample.
- [ ] B5.4 Test Chromium, Firefox, WebKit, physical Android, iOS, tablet and installed PWA. Check screen reader, reduced motion, contrast, scroll and drag responsiveness. Measure the plan's Android 4G targets of FCP under 2.5 s, punch INP under 200 ms and initial gzipped JS under 250 KB.
- [x] B6.1a Scoped Admin navigation checks, all eight routes.
- [x] B6.1 Commit repeatable screenshot and geometry tests for alignment, visible hit areas, focus, dialog clearance and overflow. Add a scoped single-return-link regression for all eight nested Admin routes, keyboard activation, direct loads, permissions and active global navigation.
- [x] B6.2 Run lint, typecheck, unit tests, build, API pin verification, full Playwright suite, production PWA checks and diff checks per [root runbook](RUNBOOK.md). Record exceptions and green main CI before marking shipped. Keep owner acceptance separate.

## Progress log

| Date | Subtask | Outcome and evidence | Remaining work |
|---|---|---|---|
| 2026-12-28 | B1.1–B1.5 | Frontend `46bfc60` and `58d9bce`, [green main CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52240962041). 151 unit tests passed locally. Desktop and mobile popup focus tests passed after fixing tooltip Escape handling. Root tracking commit `cc37675`. | B2.1 next. Pilot acceptance open. |
| 2026-12-28 | B1.5 | 704 mocked Chromium samples across 32 screens and 11 widths from 320 to 1920 px, English/light and Hindi/dark. No page overflow detected. Each nested Admin page had one local return link. Task detail overlap flags involved a hidden editor. Open editor clearance measured 36 px at 360 and 1440 px. | Temporary measurements only. Operator, other theme combinations, full state coverage and permanent browser checks remain open. |
| 2026-12-28 | B2.1a | Shared Roles search and paired person field. Before fix 514 px client width at 1440. Four Chromium cases passed at 360 and 1440 in English/light and Hindi/dark including both rail modes on desktop. Inspected mobile Hindi and desktop English screenshots. | Remaining B2.1 controls next. Gates and CI passed below. |
| 2026-12-28 | B2.1 | Shared limits now apply in dialogs. Selected person wraps in assignment heading. Four Roles tests passed with mixed-script name, filtered request and selection reset. Two task popup cases passed for native timestamp width, overflow and Escape focus. | B2.2 next. Other browsers and device pickers remain in B5.4. |
| 2026-12-28 | B2.2 | Local typography token and permission badge draft. Chromium measured expected title, section, label, field and clear button metrics in English. Native search placeholder measured 16 px, 400, line height normal despite explicit body font then important line height. Removed ineffective override. | Two-attempt stop. Resolve native placeholder verification before continuing typography, then B2.3. Batches 3–6 remain open. |
| 2026-12-28 | B2.1 release | Frontend `45df553` passed local lint, typecheck, unit tests, API pin, build and diff checks. [Green main CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52250840034) includes full Chromium suite and image push. | B2.2 local draft excluded. Owner acceptance open. |
| 2026-12-28 | B2.2 | Owner chose visual placeholder verification. Reviewed 8 Chromium screenshot pairs with identical native placeholder and entered text, English and Hindi in both themes at 360 and 1440. Improved contrast using ink-muted. Stable 44 px height, 16 px/400 placeholder, 24 px input line height. Computed role checks include isolated tab, column, badge, hint and alert samples. | Native placeholder line height remains browser-managed. B2.3 next. |
| 2026-12-28 | B2.3 | Shared dropdown keyboard focus and native picker, checkbox, radio and file interaction styles. CSV width and template gap verified on Chromium desktop and mobile, screenshots inspected. Six control unit tests passed including busy Load more. Switch shares Checkbox. Untracked pagination excluded. | B2.4 next. |
| 2026-12-28 | B2.4 | Constrained tooltip top and bottom edges. Eight Roles browser cases passed with 44 px clear target, keyboard activation, desktop hover and Escape preserving query. Pending pagination ignores repeated action. Screen-specific checks continue in B4. | B2.5 next. |
| 2026-12-28 | B2.5 | Removed redundant Roles dividers. Shared loading, empty and error feedback with localized retry for role register. Desktop and mobile Chromium passed timeout then recovery without false empty state. Screen reviews still pending. | B3.1 next. |
| 2026-12-28 | B3.1a | Six focused tests passed for validation and People, including whitespace, malformed phone and correction. Reviewed pinned DTOs and existing upload limits. | B3.2 shift constraints next. Other identifiers and file limits still need review. |
| 2026-12-28 | B2.2 release | Frontend `51f2cbf`, [green main CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52254831139). | Native placeholder verified visually. |
| 2026-12-28 | B3.1b | Two CSV browser tests rejected files one byte over 2 MiB and accepted a replacement for server validation. | Server parses import rows. Check other forms in B4. |
| 2026-12-28 | B3.2a | Desktop and mobile tested overnight break equal to duration, equal preferred and latest starts, reversed task dates and successful corrections. Inspected all four shift error captures. | More date pairs in B4. |
| 2026-12-28 | B3.3a | Task and shift fields focused with linked errors. Shift name retained on 503. | Real keyboards in B5. |
| 2026-12-28 | B3.4a | Two same-turn shift submissions issued one request. Retry after 503 succeeded on both viewports. | Other interaction paths in B4 starting with Today. |
| 2026-12-28 | B2.3–B2.5 | Frontend `2f4e926`, [green main CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52255636601). | Batch 2 shipped. |
| 2026-12-28 | B3.1a–B3.4a | Frontend `3bf11a7` passed local lint, typecheck, 152 unit tests, build and API pin. | Full device coverage open. |
| 2026-12-28 | B4.1 | Reviewed Today timeline, coarse location, retry, offline and synced screenshots. Eight production Chromium PWA cases passed on port 3187. | Camera denial and device tests open. |
| 2026-12-28 | B4.2–B4.3 | Inspected calendar, board, create, detail and task popup captures. Keyboard, stale move, archive and collaboration tests ran. | Additional long and nested states remain. |
| 2026-12-28 | B4.4–B4.7 | Reviewed leave review and request, balance table, Team, timesheet warning, report exports, notifications, login, reset and invitation screenshots. | Security, consent and alternate locale states need more coverage. |
| 2026-12-28 | B4.8 | Visual review caught radius covering two points and hover washing out selected policy text. Moved radius to its own row and preserved selected colors. Four desktop/mobile geometry and hover tests passed with inspected screenshots. | Wider matrix in B5. |
| 2026-12-28 | B4.9–B4.10 | Inspected People conflict, hierarchy, Roles, shift errors, holiday, status and audit captures. | Additional negative cases open. |
| 2026-12-28 | B4.11 | Initial suite 164 passed, four mobile operator cases missed port 3000. Started production frontend on 127.0.0.1:3000. All eight mocked operator cases passed on rerun and reviewed lock, provisioning failure and invitation captures. | No live provisioning or credentials used. |
| 2026-12-28 | B6.1a | 16 Chromium tests passed with denied resources, one local link, active global Admin, keyboard return, focus visibility and overflow checks. | B5.3 next. |
| 2026-12-28 | B3 release | [Green frontend CI for 3bf11a7](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52256496203). Confirmed login and reset identifiers retain existing server authentication rules, Leave end date uses start as minimum, and conditional half-day test passed. | Cross-form and real keyboard checks remain. |
| 2026-12-28 | B4.1 | Denied camera and retry covered in 14 Today unit cases. Interrupted full drag reset without submitting, then offline keyboard punch synced once. Today now retains the title on failed load and retries only missing resources. Four locale/theme screenshots reviewed. | Voice and hardware checks remain. |
| 2026-12-28 | B4.2–B4.7 | Reviewed desktop and mobile samples including long unbroken task and inbox strings, restore 409 with button re-enabled, Hindi dark security, MFA and both consent pages. Desktop scaling simulation at 125% and 200% had no page overflow on long task list, restore and notification pages. Leave lifecycle, conditional half-day, exception warning, approval, Reports scheduling and auth recovery tests passed. | Nested dialogs, real autofill and screen readers still open. |
| 2026-12-28 | B5.1–B5.3 | 1,232 Chromium geometry checks using 22 routes, four locale/theme pairs and 14 widths from 360 to 2560 including 820 by 390 landscape. Reduced motion, synthetic session and denied data. Initial Today missing h1 fixed. Repeat had zero page overflow, missing headings or route/language/theme mismatches. | Populated data tested separately. No native safe area or keyboard simulation. |
| 2026-12-28 | B5.4a | 42 focused engine cases passed across Chromium, Firefox and WebKit for Roles, Admin sections, return links and picker. Checked all link edges directly after WebKit rounded intersection ratios. Single production Chromium Pixel 7 emulation, cold Today with mocked APIs, 4x CPU throttle, 100 ms latency and 4 Mbps down. FCP 664 ms, max observed click/keyboard event 112 ms, initial scripts 238704 bytes gzip. | Lab event durations are not field INP. No physical Android, iOS or tablet detected. |
| 2026-12-28 | B6.2 | 184 local Playwright cases passed. Production worker, manifest, cancellation, missing Today data retry and punch sync passed all eight cases after latest build. Lint, typecheck, 152 unit tests, build, pin and scoped diff checks passed. | Await final main runs. |
| 2026-12-28 | B4.3, B6.1 | Reproduced nested subtask Escape closing both panels at 360 px. Stopped React cancel propagation and verified child to parent to list focus at 360, 820 landscape and 1440 px. Inspected screenshots. Four popup cases passed. [Green CI for 7b3bf15](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52257881200) covers Admin, geofence, slider and camera checks. | Nested fix gates pending. |
| 2026-12-28 | B4.1 release | [Green frontend CI for 8e8cb0c](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52258263467) covers Today retry and heading. | B4.3 nested fix pushed as `f4addc7`. |
| 2026-12-28 | B4.3 | Full local Chromium suite passed 186 cases after nested fix. | Monitor CI. |
| 2026-12-28 | B4.7, B5.1a | Touch probe found 16 px shrink on password reveal. Shared credential width fixed. Five widths 360–2560 now measure zero right-edge offset, 44 px toggle and stable width. Inspected concealed and visible screenshots. Four login/reset browser tests passed. Synthetic input, required errors and repeated submit produced one request. | Real password manager and touch hardware remain open. |
| 2026-12-28 | B4.11, B5.4 | Operator loopback mocked UI passed. Local Docker engine unavailable, no Redis listener on default port. No live tenant provisioned. No connected phone or tablet detected. | Live operator verification needs isolated services. Installed PWA and hardware tests remain open. |
| 2026-12-28 | B4.3, B4.7, B6.2 | [Nested dialog CI for f4addc7](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52259105460) and [credential alignment CI for 68fa48d](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52259532718) green including image push. Final local lint, typecheck, 152 unit tests, build, pin, 186 Chromium cases, eight production PWA checks and scoped diff checks passed. Local screenshot gallery at .local-logs/phase1-visual-checks.html. | B5.4 device verification next. Remaining open checkboxes and pilot acceptance are separate from CI. |
