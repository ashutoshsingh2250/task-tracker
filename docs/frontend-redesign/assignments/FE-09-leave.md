# FE-09 — Leave

/leave

Start after [FE-08](FE-08-task-editor-and-collaboration.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `components/workspaces/leave-screen.tsx`
- `components/workspaces/leave-management-panels.tsx`
- `features/leave/api.ts`
- `features/leave/leave-request-form.tsx`
- `features/leave/leave-type-form.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Personal / reviews / calendar / administration, balances beside request | View selector / balances / request / history |

## Work in order

1. Default to personal leave. Expose reviews, approved dates, adjustments and type controls according to actual grants. Use compact numerical balances and a labeled manager-to-HR sequence. Keep dates and precise first or second half labels in the team view.
2. Use existing cursor responses for directories and balances beyond 100 entries. Never show reasons or type in team calendar. Map accrual options to monthly, yearly and onJoin translations. Distinguish duplicate code, duplicate name, in-use and last-active conflicts.
3. Show person, year, type and signed change before confirming a nonzero adjustment. Preserve input on failure, reset after success, clear stale person-specific feedback and refresh personal, team and Today balances.

## Acceptance

- [ ] Test first type, inactive types, half days, cancellation, manager handoff, second directory page, failed retry and successful adjustment exactly once. Scope assertions to the correct table.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/leave.spec.ts
```

Suggested commit — `feat(ui): leave (FE-09)`. Record the result in [progress](../PROGRESS.md).
