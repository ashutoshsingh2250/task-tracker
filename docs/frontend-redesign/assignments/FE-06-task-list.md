# FE-06 — Task list

/tasks

Start after [FE-05](FE-05-today.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `components/task-workspace.tsx`
- `components/status-priority.tsx`
- `features/tasks/api/tasks.ts`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Title + create / aligned filter bar / title, status, priority, due | Create / search + filters / two-line task rows |

## Work in order

1. Keep view selection next to the title. Align all filter labels above equal-height controls. Keep search flexible and show a clear filters action when applicable.
2. Align row contents with headers. Wrap long titles on mobile and keep status and due information available. Use text and shape for overdue and priority.
3. Preserve existing filter values, sorting, query keys, cursors and task links. Distinguish no tasks from no matches. Offer creation only where authorized.

## Acceptance

- [ ] Exercise search, filter reset, long titles, overdue dates, pagination and return from details. Check narrow Hindi layout.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/tasks.spec.ts
```

Suggested commit — `feat(ui): task list (FE-06)`. Record the result in [progress](../PROGRESS.md).
