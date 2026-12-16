# FE-11 — Team attendance

/team

Start after [FE-10](FE-10-weekly-timesheets.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `components/workspaces/team-screen.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| View tabs / filters / register + investigation drawer | View selector / concise rows / full detail |

## Work in order

1. Separate live board, register, flagged punches and corrections. Keep filters and pagination context within the selected view.
2. Align person, site, times and labeled flags. Group investigation and decision controls together. Retain required review notes and supersession confirmation.
3. Request maps and selfies only after explicit action. Keep short-lived URLs out of persistent storage and clear expired details. Preserve review invalidation.

## Acceptance

- [ ] Test restricted access, empty queue, paging, map and selfie request timing, expiry, rejection and replacement confirmation.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/app-shell.spec.ts
```

Suggested commit — `feat(ui): team attendance (FE-11)`. Record the result in [progress](../PROGRESS.md).
