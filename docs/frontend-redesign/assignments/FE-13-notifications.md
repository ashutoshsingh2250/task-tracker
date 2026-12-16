# FE-13 — Notifications

/notifications

Start after [FE-12](FE-12-reports.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `app/(app)/notifications/page.tsx`
- `features/notifications/notifications-screen.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Inbox / grouped rows / preferences panel | Inbox / settings switch / chronological rows |

## Work in order

1. Follow the route import into features. Do not implement against the example screen in components/workspaces. Remove obsolete preview code only after confirming no consumers.
2. Group by localized date, mark unread with text and shape, preserve reading order and actions. Separate email and push controls from inbox content.
3. Keep unavailable, denied and iOS guidance. Show delivery failures only for authorized viewers. Keep permission requests user-initiated.

## Acceptance

- [ ] Exercise mark read, empty inbox, denied and unsupported push, unsubscribe and restricted failure history. Ensure no sample updates appear.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/notifications.spec.ts
```

Suggested commit — `feat(ui): notifications (FE-13)`. Record the result in [progress](../PROGRESS.md).
