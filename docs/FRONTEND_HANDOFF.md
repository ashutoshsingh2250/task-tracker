# Phase 1 frontend polish — agent handoff

**Last updated 2027-01-02 · People shifts, task names and slider colors live · Device checks and pilot acceptance open**

## Resume here

The pilot runs backend and worker `8a90f1c` and frontend `0bced71`. Next verify **B5.4** with a screen reader and collect Android 4G field timings for the Attendance dialog. Compare with the variable emulated opening times below. The owner authorized responsive browser emulation for mobile coverage. Keep spoken output, native credential managers and field performance separate. No Android or iOS device was detected locally. Preserve the unrelated pagination and Reports edits.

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

Browser checklist results use the owner-approved mobile emulation scope. Checked items mean the listed behaviors were exercised across representative workflows. Native keyboards, actual browser zoom, password managers and physical sensors remain device follow-ups. The form audit lists residual combinations.

## Batch 3 — validation and recovery

- [x] B3.1a Required text, role name and international phone checks with hint retention.
- [x] B3.1b CSV size boundary and corrected upload.
- [x] B3.1c Operator names, slug, empty/oversized logo and same-file retry.
- [x] B3.1d Task status name and position constraints, inactive rows and correction.
- [x] B3.1e Numeric minima, maxima, out-of-range and fractional values across session, policy, coordinates, radius, grace and overtime.
- [x] B3.1 Audit required and whitespace-only values, lengths, numeric bounds and steps, email, phone, identifiers and file limits against the existing contract.
- [x] B3.2a Task ordering and shift break, duration and window checks.
- [x] B3.2b Leave date reversal, correcting only the start, retained end date, same-day half-day submission and cancellation.
- [x] B3.2c New task reversed dates, hidden field reveal, equal timestamps and corrected submission.
- [x] B3.2d Flexible zero duration and 16 hours plus one minute rejected, corrected value accepted.
- [x] B3.2 Validate related dates, shift duration, breaks, flexible windows and conditional fields. Test boundaries and corrected values.
- [x] B3.3a Accessible errors, first field focus and shift draft after failure.
- [x] B3.3b Linked date error, native date focus fallback and error removal across three browser engines.
- [x] B3.3 Link localized errors to fields, reveal the first error and keep it visible with its input above keyboards and footers. Preserve drafts after server failures.
- [x] B3.4a Duplicate shift submission and retry.
- [x] B3.4b Operator and comment duplicate submits, comment failure and retry.
- [x] B3.4c New task repeat submit, 503, retained draft and retry.
- [x] B3.4d Holiday conflict, interrupted invitation and approval retry with repeated submits.
- [x] B3.4 Prevent duplicate actions on click, key repeat or touch. Verify cancellation, retry and pending recovery. Server retains authority over attendance, time, permissions and geofences.

## Batch 4 — remaining screen reviews

Check each row after reviewing screenshots and negative cases. These are follow-up reviews even where shared fixes already landed.

- [x] B4.1a Green check-in and red check-out on the Today launcher and online and offline sliders.
- [x] B4.1 Today and offline Today — punch cancellation, location and camera failures, offline queue, retry and sync.
- [x] B4.2 Task list, board and calendar — long records, advanced filters, column movement, scrolling and dense dates.
- [x] B4.2a Show task assignment names across cards, detail pages, dialogs, Today and audit history.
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
- [x] B4.11 Operator console — dedicated loopback review using the root runbook. Keep operator credentials private.

## Batches 5 and 6 — verification and release

- [x] B5.1a Touch, reveal, repeat submit and input geometry regression.
- [x] B5.1b Operator keyboard paste, focus, shared input heights and contrast in both themes.
- [x] B5.1c Task creation hover, pressed geometry, busy, repeat click and 503 recovery in four language and theme combinations.
- [x] B5.1 Test hover, focus, pressed, selected, disabled, read-only, busy, valid, invalid and recovery states. Exercise keyboard, paste, autofill, touch and interrupted input.
- [x] B5.2a Denied access matrix and populated or empty screen samples.
- [x] B5.2b Task status loading, failure, empty, full, forbidden and session expiry samples.
- [x] B5.2c Mobile invitation email, holiday conflict and failed approval in both languages and themes.
- [x] B5.2 Check loading, empty, populated, long and missing data, denied access, expired session, offline and retry. Test both languages in both themes.
- [x] B5.3a Desktop browser viewport sweep across both themes and languages.
- [x] B5.3b Operator validation at breakpoint edges and rotation in all three engines.
- [x] B5.3c Task creation with emulated safe areas, short screens, rotation and scaling.
- [x] B5.3 Check widths 360, 390, 768, 820, 1024, 1280, 1440, 1920 and 2560 px and both sides of breakpoints. Include landscape, rotation, short heights, safe areas, open keyboards, 125% scaling and 200% zoom.
- [x] B5.4a Browser engine checks and simulated 4G sample.
- [x] B5.4b Desktop headless Chrome installation, standalone display and offline Today.
- [x] B5.4c Verify pilot touch submission, dialog timing and accessible approval retry states with synthetic data.
- [ ] B5.4 Test Chromium, Firefox, WebKit, physical Android, iOS, tablet and installed PWA. Check screen reader, reduced motion, contrast, scroll and drag responsiveness. Measure the plan's Android 4G targets of FCP under 2.5 s, punch INP under 200 ms and initial gzipped JS under 250 KB.
- [x] B6.1a Scoped Admin navigation checks, all eight routes.
- [x] B6.1 Commit repeatable screenshot and geometry tests for alignment, visible hit areas, focus, dialog clearance and overflow. Add a scoped single-return-link regression for all eight nested Admin routes, keyboard activation, direct loads, permissions and active global navigation.
- [x] B6.2 Run lint, typecheck, unit tests, build, API pin verification, full Playwright suite, production PWA checks and diff checks per [root runbook](RUNBOOK.md). Record exceptions and green main CI before marking shipped. Keep owner acceptance separate.

## Form audit evidence

Reviewed the form inventory under app, components and features against openapi/openapi.json pinned at backend 96e30da. Some schemas specify types without client limits. Keep server validation authoritative. This is a source review plus selected runtime checks. A passing flow does not establish every negative case.

| Area | Controls and checks | Remaining coverage |
|---|---|---|
| Login, recovery, MFA, consent | Trim tenant, identifier and code. Preserve password input. Reset length 12–128 and matching confirmation. Invitation and MFA recovery paths covered by existing tests. | Saved credentials, native OTP suggestions and screen reader speech. Chrome address autofill passed on People. |
| Admin, People, Organization, Roles, operator | Session bounds 5–1440 minutes, 1–720 hours and 1–50 sessions. PNG, JPEG and WebP logos 1–2097152 bytes. CSV size ceiling 2 MiB, server dry run. International phone, email, slug, required name and whitespace checks. | Full combinations of optional identity and hierarchy fields, native file chooser cancellation and server-side import row errors. |
| Sites, policy, shifts, holidays | Latitude ±90, longitude ±180, radius 20–5000. Six policy min/max pairs match pin. Shift grace 0–120, overtime 0–480, paid/unpaid, overnight, break and window validation. | Native picker interruptions and additional combinations of holiday editing conflicts. |
| Tasks and statuses | Titles 200, description 5000, recurrence 200, status name 50 and API position 0–19. Attachment cap 25 MiB. Comment, upload, restore, status conflict and nested Escape cases exercised. | Storage service delivery and server recurrence parsing. Exact attachment limit passed with mocked PUT. |
| Leave, timesheets and Team | Leave accrual 0–100 and balance note 500. Single and multi-day inputs, conditional half-day removal, time entry 1–1440 whole minutes and note 500. Review comments limited to 500, three trimmed characters for punch review. | Leave approval 503 and retry passed. Team correction and timesheet approval each recovered after a simulated 503 on the pilot. Additional failure combinations remain unverified. |
| Reports, audit, notifications | Date range helpers tested, schedule interval 1–366, report year 2000–2100, restricted views and delivery failure states. | Report histories tested in both languages and themes. Unavailable push preferences passed across all three engines and four language/theme combinations. Additional filter combinations remain unverified. |

## Remaining verification procedure

Record device, OS, browser version, build, language, theme and route with each result. Use synthetic records and keep identifiers, credentials, codes, camera images and exact locations out of evidence. No attached Android or iOS hardware was found in the Windows device inventory.

1. On a mid-range Android phone, iPhone and tablet, open the HTTPS pilot with an isolated test account. Repeat in the installed app. Use light and dark modes in English and Hindi. Check portrait, landscape, split view and rotation during data entry. Verify the last action clears the notch, keyboard and home indicator.
2. Use a saved test login, paste a code, switch apps and return. Check password visibility and preservation after failure. Correct a reversed leave range by changing only the start. Inspect the end date, message and focus. Retry a failed comment and reselect the same logo. Cancel a file picker. Confirm one request per double tap and no draft loss.
3. With TalkBack and VoiceOver, navigate login, Today, task editor, nested subtask, leave and upload controls. Confirm the field name, hint, invalid message, busy state and result are announced. Dismiss one dialog at a time and verify focus returns. Repeat using reduced motion, 125% display scaling and 200% browser zoom. Check native pickers and long lists.
4. On a test shift, cancel a partial drag, deny and restore location and camera access, then complete one offline punch. Reconnect and verify exactly one record in the test register. Check offline Today and relaunch from the installed icon with the service worker active.
5. On Android 4G, clear site data before cold visits, record FCP and compressed initial script bytes, then collect interaction timing for opening the punch dialog, dragging, confirming and retrying. Record the field INP distribution separately. Investigate FCP at or above 2.5 seconds, punch INP at or above 200 ms or initial gzip at or above 250 KB.

## Progress log

- 2027-01-02 ? Deployed 31aa9f9 after SSH access returned and an encrypted database backup completed. All seven containers healthy. Public app returned 200, API schema included assignedByName and shiftId, and signed-out auth/me returned 401. Signed-in pilot checks remain open.

- 2027-01-02 ? Frontend 0bced71 uses the success token for check-in and retains the signal token for check-out. Desktop and emulated mobile Chromium verified the handle color before and after offline punch sync. Pilot SSH access remains pending.

- 2027-01-02 ? Task assignment names in frontend c97d4c8 and backend 8a90f1c. Both main CI runs passed and published images. All 42 local desktop and mobile task tests passed, covering the board, list, popup and full editor. Pilot SSH on port 22 remains unreachable.

- [x] 2027-01-02 - Shift display, filters, dated invites and edits, current rosters and optional CSV assignment. Passed 456 backend unit and 685 integration cases, 154 frontend unit and 12 production People and Shifts browser cases. Hindi dark layout checked at six widths from 360 to 1440 px. Calendar and leave test dates corrected for the year boundary. [Backend CI](https://github.com/ashutoshsingh2250/task-tracker-backend/actions/runs/53303949312) and [frontend CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/53304958079) passed and published both images. The frontend pin matches the backend CI artifact.
- [ ] Pilot rollout for shift changes. SSH timed out before authentication. HTTPS login responded. Confirm the trusted deployment IP in the provider console. No schema migration needed.

- [x] 2026-12-29 - People invites and full-profile edits now use a manager dropdown with employee code or email, current assignment, clearing and pagination. Frontend `b4d0f7b` passed 154 unit tests and eight desktop/mobile People cases. Hindi dark production checks passed manager list failure and retry on both sizes. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52517865421) passed. The pilot ran the published image with all services healthy. Verified duplicate-name selection and the submitted manager ID on mobile and desktop with mocked users and invitation responses.

- [x] 2026-12-28 - Replaced four static geofence presets with a Leaflet map, draggable pin, radius preview and optional browser location in English and Hindi. Frontend `a8d31d5` passed 153 unit tests and 16 desktop/mobile Admin configuration checks with simulated tiles and APIs. Four production checks and Hindi dark touch dragging passed. [Frontend CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52350402235) passed. Verified the deployed image, seven healthy services and real OpenStreetMap tile responses with origin-only referrers. A mobile tap populated both fields and displayed the radius with synthetic site data.

- 2026-12-28 - Deployed green frontend main `80da26c` to the pilot. Verified the running image ID against the pulled image, seven healthy services and HTTPS login status 200. Backend and database unchanged. B5.4 remains open.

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
| 2026-12-28 | B4.11 | Started Docker Desktop, migrated disposable PostgreSQL 16 and used private Redis 7 on loopback. Production Chromium GET 200, blank name blocked, two synchronous submits produced one 201 and a queued invitation. Locked console, removed key and stopped disposable services. Reviewed .local-logs/operator-invalid.png and operator-created.png at 390 and 1280. | No mail worker or delivery test. Regression gates next. |
| 2026-12-28 | B3.1c, B3.3, B3.4b | Eight Chromium cases passed on mobile and desktop. Inspected logo and comment error screenshots in .local-logs. Separated attachment errors, retained failed comment drafts and linked errors to controls. | Status name and position drift found during pinned schema review. Fix and repeat gates. |
| 2026-12-28 | B5.3b | Operator invalid state passed 324 checks across Chromium, Firefox and WebKit, English and Hindi, light and dark, reduced motion and touch. Used 27 viewport stops per combination including landscape and return to portrait. Checked first field focus, four linked messages, language, theme and overflow. Reviewed Hindi dark 360 and Hindi light 820. | Native safe areas, keyboards and assistive technology remain open. |
| 2026-12-28 | B3.1d, B5.2b, B6 | Frontend 1510ef2. Corrected 40 to 50 character limit, required positions 1?20 map to 0?19 and exclude inactive records in the default. Status lifecycle passed. Chromium at 390 px exercised six states in both themes and languages. Expiry redirected to login. Inspected Hindi dark screenshots and English active limit. 152 unit tests passed with three workers after concurrent build timeout. 190 Chromium cases passed after targeting the shift error text instead of the Next route announcer. Eight production PWA checks passed. | Operator contrast next. |
| 2026-12-28 | B5.1, B5.4 | Seven production Firefox flows passed. All seven production WebKit API mocks initially failed with worker enabled, passed on development and passed on production with Playwright serviceWorkers block for interception. Chromium production PWA suite ran separately with workers enabled. Paste of three spaces blocked in operator. Measured credential border contrast 1.48 dark and 1.83 light. | Apply shared control and check both themes. WebKit installed PWA open. |
| 2026-12-28 | B5.1, B6 | [1510ef2 green main](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52267290274). Operator controls now match timezone height. Idle border contrast 3.93 light and 5.49 dark. Reviewed both blank paste errors. Local 152 unit, 190 Chromium and eight PWA passed. | Reproduced stale aria-invalid after correcting the start of a leave request. Recheck and repeat gates. |
| 2026-12-28 | B3.2b, B3.3b, B5.1b | Confirmed stale error before correction. WebKit submitted a date below min without firing native invalid, so the leave guard now focuses the end field directly. Correcting only the start keeps the end and clears the message. Six focused Firefox and WebKit cases passed, plus Chromium mobile and desktop. Four Chromium locale/theme combinations retained the corrected date with zero errors. Inspected 360 portrait and 820 landscape. | Physical pickers and keyboards open. |
| 2026-12-28 | B5.3b | Repeated all 324 operator checks after applying the shared field style. WebKit mocks needed worker isolation again. New 18-image gallery at .local-logs/phase1-recovery.html including the live console, contrast changes, dates, comments, logo and status limit. | Local synthetic visual evidence only. |
| 2026-12-28 | B5.4, B6 | 600fb09 passed local lint, typecheck, 152 unit, build, API pin, 190 Chromium and eight production PWA cases. Three cold Pixel 7 Chromium emulations, mocked Today, 4x CPU, 100 ms latency, 4 Mbps. FCP 640/708/596 ms, maximum interaction event durations 184/176/208 ms. Gzipped scripts 238775 bytes at load, 262122 at network idle. Earlier fast key burst reached 248 ms. | Some events exceeded 200 ms. Field INP remains unknown. Found creation missing the task editor date guard. Verify the correction and release. |
| 2026-12-28 | B3.2c, B3.4c, B5.1c | [600fb09 green main](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52269230564). Added task creation date guard and synchronous pending lock. WebKit focused the input but clipped its label. Centered the field and verified in 12 engine, language and theme combinations. All four Chromium combinations exposed the error in the accessibility tree, had stable pressed bounds, one POST, disabled busy button and restored draft after 503. | Screen reader speech and real touch remain open. |
| 2026-12-28 | B5.3c, B5.4b | Sixteen Chromium checks at 360×400, 820×390, 1024×640 at 1.25 device scale and 640×400 at 2, with 30/34 px emulated insets. Confirmed due label, error, hit test and overflow. Inspected short and landscape Hindi and WebKit before/after. Installed in temporary desktop Chrome, explicitly selected standalone, observed standalone media query and offline Today, then uninstalled. Updated gallery to 28 captures. | No hardware zoom, physical safe area or mobile installation claim. |
| 2026-12-28 | B6 | Frontend [f3ffbed green main including image push](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52270138328). Passed lint, typecheck, 152 unit, production build, pin verification, 192 Chromium, eight production PWA and scoped diff checks. Cold emulated Today FCP 788 ms, initial scripts 238927 bytes gzipped, maximum observed event 120 ms. | Earlier slower samples still apply. Continue the remaining form and device checks above. Pilot acceptance remains open. |
| 2026-12-28 | B3.4d | Removed early holiday reset. Preserved name, site and date on 409. Prevented invitation cancellation while pending. Invalid email received focus. Repeated submissions produced one request, failed invitation and leave approval retained input and retries succeeded. First pass 152 unit and 192 Chromium cases. | Verify extended guard, shift boundaries and mobile emulation. |
| 2026-12-28 | B3.2d, B3.4d, B5.2c | 510e406 adds a synchronous pending guard for 12 screens and panels. 152 unit, 192 Chromium, eight production PWA, build, lint, types and pin passed. 36 touch flows at five viewport stops each in Chromium, Firefox and WebKit across English/Hindi and light/dark. Reviewed invitation, conflict and retained approval screenshots. Replaced a network-idle wait with a rendered control wait for People. | Mocked requests with worker isolation. Main CI passed below. |
| 2026-12-28 | B3.1e | 840 browser validity probes on 14 actual numeric controls against the pinned schema. Five values per input, three engines, both themes and languages. All passed. | Blank controls converted to zero on save. Test explicit input requirement in the complete settings and shift forms. |
| 2026-12-28 | B3.1 to B3.4 | [510e406 passed](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52275827191) and [d5ba5d3 passed](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52276600031). Required explicit settings and shift numbers. 1008 probes including blanks across 14 controls, three engines and four language/theme combinations. Twelve shift cases rejected 16 hours plus break, accepted paid 16 hours and unpaid 15:59 plus one minute. Three engines rejected 25 MiB plus one byte and accepted exactly 25 MiB with one mocked PUT. | Storage delivery and hardware input are outside the browser check. |
| 2026-12-28 | B5.1 to B5.3 | Chrome DevTools address autofill inserted invitation email in all four combinations. Twelve touch comment tests verified read-only drafts, rotation and recovery after 503. Chromium ran 276 route samples at 390 px across four combinations, then 92 after automatic retries. All 92 expired sessions redirected. Of 23 routes, 21 made resource calls for 403 and 503. Consent and MFA had no such call. No overflow or page exceptions. | Screenshots exposed false empty Reports histories. Verify independent retries. |
| 2026-12-28 | B5.2, B6 | 80da26c stops failed and pending report histories displaying false empty states. Independent retries passed on 12 browser, language and theme combinations. First full run failed two assertions after shell encoding replaced an ellipsis. Corrected the literal and passed 196 Chromium cases. Lint, typecheck, 152 unit, build, pin, diff checks and eight production PWA cases passed. Gallery now contains 48 captures. | [Green main including image push](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/52278762584). |
| 2026-12-28 | B5.4 | Three final production Chromium Pixel 7 samples with mocked API, 4x CPU, 100 ms latency and 4 Mbps. FCP 692, 700 and 588 ms. Scripts at load 238927 bytes gzip, after network idle 262491. Largest events 192, 264 and 96 ms. Chromium accessibility tree exposed the Check in slider name, focus, bounds and value text. | Event duration exceeded 200 ms once. Actual field INP and screen reader speech remain unverified. |
| 2026-12-28 | B5.1, B5.2 | Twelve browser cases passed for MFA one-time-code semantics, interruption, rotation, continued input and unavailable browser push in notification preferences. | B5.4 spoken feedback and field measurements remain open. |

### 2026-12-28 - B5.4c pilot checks on 80da26c

- Chromium Pixel 7 emulation, service worker blocked, synthetic API and location, 4x CPU throttling, 4 Mbps download and 100 ms latency. Six cold Today visits had FCP 1580-2008 ms. Each drag submitted once. Release events took 40-104 ms. Dialog opening took 128, 400, 136, 664, 104 and 128 ms.
- Instrumented opening showed variable input delay and processing time including native showModal. Direct coordinate taps with a settling delay and no locator polling during the interaction took 192, 176, 64 and 152 ms at 4x and 40, 24, 40 and 40 ms at 1x. The runs differ in input method and timing. The spikes remain unresolved. These are Event Timing samples, not field INP.
- At 390 px, simulated 503 responses during Team correction and timesheet approval left focus on the confirmation control. Chromium exposed each error once in the accessibility tree. The correction note survived and both retries succeeded. No real approvals or punches were sent.
- No attached mobile device. Portable NVDA execution was blocked by automatic approval review. Spoken feedback and real Android field measurements remain open.
