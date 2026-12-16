# FE-22 — Responsive and accessibility review

All routes

Start after [FE-21](FE-21-language-support.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `app/globals.css`
- `components/app-shell.tsx`
- `components/page-surface.tsx`
- `components/slide-track.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Wide tables / compact rail / keyboard focus | Safe areas / virtual keyboard / zoom |

## Work in order

1. Apply the VISUAL-QA matrix. Check breakpoints just before and after each navigation transition, long names, dialogs and local scrolling.
2. Measure control sizes, text and UI contrast, keyboard order, screen reader announcements, high zoom and reduced motion. Fix shared causes first.
3. Retest affected consumers and compare against FE-00 captures. Include light and dark Hindi layouts. Record device checks that need physical hardware.

## Acceptance

- [ ] No obscured critical actions, page overflow, lost focus, clipped translations or color-only statuses. Record measured results.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/app-shell.spec.ts tests/e2e/attendance-offline.spec.ts tests/e2e/admin-config.spec.ts
```

Suggested commit — `feat(ui): responsive and accessibility review (FE-22)`. Record the result in [progress](../PROGRESS.md).
