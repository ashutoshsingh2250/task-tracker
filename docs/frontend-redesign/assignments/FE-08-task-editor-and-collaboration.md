# FE-08 — Task editor and collaboration

/tasks/new /tasks/[taskId] /tasks/archived/[taskId]

Start after [FE-07](FE-07-board-and-calendar.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `app/(app)/tasks/new/page.tsx`
- `components/task-detail-screen.tsx`
- `components/task-collaboration.tsx`
- `components/archived-task-restore.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Title + actions / main conversation + metadata column | Title / key fields / expandable details / activity |

## Work in order

1. Keep routable creation and detail screens. Prioritize title, assignee, due date and status. Group recurrence and other advanced fields in disclosures. Use the shared drawer only for existing contextual edits.
2. Separate comments, attachments, watchers, subtasks and activity by heading. Retain mention suggestions, upload progress, failure recovery and server ordering.
3. Preserve optimistic versions, archive and restore confirmations, parent warnings and unsaved values after failures. Keep focus on the edited section.

## Acceptance

- [ ] Verify creation, recurrence edits, stale update, one-level subtask, mention, attachment failure, watcher toggle and archived restore.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/tasks.spec.ts
```

Suggested commit — `feat(ui): task editor and collaboration (FE-08)`. Record the result in [progress](../PROGRESS.md).
