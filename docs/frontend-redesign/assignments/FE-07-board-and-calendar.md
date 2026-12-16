# FE-07 — Board and calendar

/tasks/board /tasks/calendar

Start after [FE-06](FE-06-task-list.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `components/task-workspace.tsx`
- `features/tasks/api/tasks.ts`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Shared toolbar / status columns or month agenda | Column selector or month controls / readable agenda |

## Work in order

1. Keep the toolbar shared with FE-06. Render dynamic status names and counts only when known. Give columns a compact header, readable task summary and per-column paging.
2. Use one navigable column at a time on phones. Preserve move controls, keyboard interaction, version checks and stale recovery. Allow wide boards to scroll locally.
3. Keep the existing server-backed month range and grouped agenda. Localize headings and dates consistently. Retain undated handling and navigation across year boundaries.

## Acceptance

- [ ] Exercise a custom status, empty column, next column page, stale move and December to January. Verify inactive admin statuses never enter the board.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/tasks.spec.ts
```

Suggested commit — `feat(ui): board and calendar (FE-07)`. Record the result in [progress](../PROGRESS.md).
