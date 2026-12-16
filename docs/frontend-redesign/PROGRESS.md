# Workline progress

Start at the first unfinished row. A verified dependency is sufficient for the next assignment. Only the owner may mark a visual review complete.

| Guide | Assignment | Depends on | State | Commit and CI | Evidence | Owner review |
|---|---|---|---|---|---|---|
| [FE-00](assignments/FE-00-visual-baseline.md) | Visual baseline | None | Verified | Frontend `7e423d6`, no app commit. Root `a456d0d`. [CI](https://github.com/ashutoshsingh2250/task-tracker/actions/runs/49831044093) green | [FE-00](evidence/FE-00.md). Captures outside Git: `task-tracker-evidence/fe-00`. Smoke and app shell: 34 passed | Pending |
| [FE-01](assignments/FE-01-brand-and-tokens.md) | Brand and tokens | FE-00 | Verified | Frontend `8e4f757`. Root `f78a1a2`. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/49837917908) green | [FE-01](evidence/FE-01.md). Captures outside Git: `task-tracker-evidence/fe-01` | Pending |
| [FE-02](assignments/FE-02-shared-controls.md) | Shared controls | FE-01 | Verified | Frontend `ce5be17`. Root `7bf6e3d`. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/49843692350) green | [FE-02](evidence/FE-02.md). Captures outside Git: `task-tracker-evidence/fe-02` | Pending |
| [FE-03](assignments/FE-03-application-shell.md) | Application shell | FE-02 | Verified | Frontend `becc68c`. Root `3e6e42e`. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/49849116662) green | [FE-03](evidence/FE-03.md). Captures outside Git: `task-tracker-evidence/fe-03` | Pending |
| [FE-04](assignments/FE-04-authentication.md) | Authentication | FE-03 | Verified | Frontend `b614974`. Root `a443ff0`. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/49855538368) | [FE-04](evidence/FE-04.md). Captures outside Git: `task-tracker-evidence/fe-04`. Smoke 18, full e2e 102 | Pending |
| [FE-05](assignments/FE-05-today.md) | Today | FE-04 | Verified | Frontend `05cfdf0`. Root `b2fbfcb`. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/49863631250) | [FE-05](evidence/FE-05.md). Captures outside Git: `task-tracker-evidence/fe-05`. App shell and offline 20, full e2e 102 | Pending |
| [FE-06](assignments/FE-06-task-list.md) | Task list | FE-05 | Verified | Frontend `e234f38`. Root `f1b10ad`. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/49866349484) | [FE-06](evidence/FE-06.md). Captures outside Git: `task-tracker-evidence/fe-06`. Tasks e2e 24, full e2e 102 | Pending |
| [FE-07](assignments/FE-07-board-and-calendar.md) | Board and calendar | FE-06 | Verified | Frontend `4e99d68`. Root `219d601`. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/49868814441) | [FE-07](evidence/FE-07.md). Captures outside Git: `task-tracker-evidence/fe-07`. Tasks e2e 24, full e2e 102 | Pending |
| [FE-08](assignments/FE-08-task-editor-and-collaboration.md) | Task editor and collaboration | FE-07 | Verified | Frontend `07f8e00`. Root `46ae4e8`. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/49872130780) | [FE-08](evidence/FE-08.md). Captures outside Git: `task-tracker-evidence/fe-08`. Tasks e2e 24, full e2e 102 | Pending |
| [FE-09](assignments/FE-09-leave.md) | Leave | FE-08 | Verified | Frontend `cab73f3`. Root `53a53e2`. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/49875523182) | [FE-09](evidence/FE-09.md). Captures outside Git: `task-tracker-evidence/fe-09`. Leave e2e 10, full e2e 104 | Pending |
| [FE-10](assignments/FE-10-weekly-timesheets.md) | Weekly timesheets | FE-09 | Verified | Frontend `eada921`. Root `6e7eca1`. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/49877594239) | [FE-10](evidence/FE-10.md). Captures outside Git: `task-tracker-evidence/fe-10`. Timesheets e2e 4, full e2e 104 | Pending |
| [FE-11](assignments/FE-11-team-attendance.md) | Team attendance | FE-10 | Verified | Frontend `92548b8`. Root `35b6c56`. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/49880085376) | [FE-11](evidence/FE-11.md). Captures outside Git: `task-tracker-evidence/fe-11`. Team e2e 4, full e2e 106 | Pending |
| [FE-12](assignments/FE-12-reports.md) | Reports | FE-11 | Verified | Frontend `553500d`. Root `035ff42`. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/49882777052) | [FE-12](evidence/FE-12.md). Captures outside Git: `task-tracker-evidence/fe-12`. Reports e2e 4, full e2e 108 | Pending |
| [FE-13](assignments/FE-13-notifications.md) | Notifications | FE-12 | Verified | Frontend `393265b`. Root `cc166a0`. [CI](https://github.com/ashutoshsingh2250/task-tracker-frontend/actions/runs/49885221237) | [FE-13](evidence/FE-13.md). Captures outside Git: `task-tracker-evidence/fe-13`. Notifications e2e 8, full e2e 112 | Pending |
| [FE-14](assignments/FE-14-admin-navigation.md) | Admin navigation | FE-13 | Not started | — | — | Pending |
| [FE-15](assignments/FE-15-people.md) | People | FE-14 | Not started | — | — | Pending |
| [FE-16](assignments/FE-16-organization.md) | Organization | FE-15 | Not started | — | — | Pending |
| [FE-17](assignments/FE-17-attendance-settings.md) | Attendance settings | FE-16 | Not started | — | — | Pending |
| [FE-18](assignments/FE-18-workspace-configuration.md) | Workspace configuration | FE-17 | Not started | — | — | Pending |
| [FE-19](assignments/FE-19-audit-and-account-security.md) | Audit and account security | FE-18 | Not started | — | — | Pending |
| [FE-20](assignments/FE-20-tenant-onboarding.md) | Tenant onboarding | FE-19 | Not started | — | — | Pending |
| [FE-21](assignments/FE-21-language-support.md) | Language support | FE-20 | Not started | — | — | Pending |
| [FE-22](assignments/FE-22-responsive-and-accessibility-review.md) | Responsive and accessibility review | FE-21 | Not started | — | — | Pending |
| [FE-23](assignments/FE-23-final-regression.md) | Final regression | FE-22 | Not started | — | — | Pending |

States are Not started, In progress, Implemented, Verified, Blocked. Record the affected repository, SHA, run link, fixture or capture location, check totals and unresolved issues. For a docs-only baseline record the compared frontend SHA. Never include private tenant data. Keep the independent Phase 1 tracker unchanged.

On 2026-12-16 the FE-00 baseline defects were corrected in frontend `6f08dfd` before FE-04. FE-14 onward stays not started until each assignment begins. See the decision log.
