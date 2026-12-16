# FE-10 — Weekly timesheets

/timesheets

Start after [FE-09](FE-09-leave.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `components/workspaces/timesheets-screen.tsx`
- `features/timesheets/time-entry-form.tsx`
- `features/timesheets/review.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Week controls + total / seven aligned rows / submit | Week summary / days / focused editor |

## Work in order

1. Put navigation and weekly total together. Align day, logged time, worked time, state and a quiet row action. Avoid seven large outlined buttons.
2. Open inline editing on desktop and a focused sheet on phones. Explain overrun warnings without blocking valid submissions.
3. Keep personal and authorized approvals separate. Preserve selected ISO Monday, whole minutes, draft and rejected edit rules and approval notes.

## Acceptance

- [ ] Verify previous week create, edit, remove, submit, warning, rejection and resubmission. Confirm the selected Monday in requests.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/timesheets.spec.ts
```

Suggested commit — `feat(ui): weekly timesheets (FE-10)`. Record the result in [progress](../PROGRESS.md).
