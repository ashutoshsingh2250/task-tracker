# FE-05 — Today

/today /offline-today

Start after [FE-04](FE-04-authentication.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `features/attendance/today-screen.tsx`
- `features/attendance/attendance-timeline.tsx`
- `features/attendance/offline-today-fallback.tsx`
- `components/slide-track.tsx`
- `components/workspaces/setup-checklist.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Date + site / 60% attendance and 40% due tasks + leave | State / timeline / track / tasks / balances |

## Work in order

1. Lead with actual attendance state and a 48–56px meaningful time. Show worked duration separately. If no time exists use a short state label. Combine redundant empty messages and omit an empty plot when no shift or punches exist.
2. Use the existing shift calculations for ticks, overnight spans and late or flagged markers. Keep tick details available to focus and touch. Place location and sync feedback adjacent to the track.
3. Keep one 56px mobile or 64px desktop slider with the 85% threshold, snap back, arrows and Enter. Preserve server confirmation, geolocation, queue signing, retry and offline fallback. Keep admin setup compact.

## Acceptance

- [ ] Check checked out, checked in, no shift, overnight, location denied, flagged, queued and replayed states. Verify tapping alone never punches and the track stays reachable without covering tasks.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/app-shell.spec.ts tests/e2e/attendance-offline.spec.ts
```

Suggested commit — `feat(ui): today (FE-05)`. Record the result in [progress](../PROGRESS.md).
