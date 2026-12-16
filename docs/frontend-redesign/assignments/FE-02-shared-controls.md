# FE-02 — Shared controls

Shared UI

Start after [FE-01](FE-01-brand-and-tokens.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `components/button.tsx`
- `components/page-surface.tsx`
- `components/status-priority.tsx`
- `app/globals.css`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Header + action / toolbar / aligned grid / feedback | Stacked fields / row actions / bottom sheet |

## Work in order

1. Extend existing exports without breaking consumers. Implement the component contracts in COMPONENT-LIBRARY in groups of controls, data surfaces, then overlays.
2. Exercise each variant with keyboard, mouse and touch in component fixtures. Use native controls and shared errors. Implement pending and disabled behavior without changing submit semantics.
3. Use one overlay implementation for modal drawers and sheets. Restore focus and prevent background interaction. Migrate one existing low-risk example of each pattern before broad adoption.

## Acceptance

- [ ] Cover accidental form submission, duplicate clicks, linked validation, focus return, sticky headings and local overflow. No public gallery route.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/app-shell.spec.ts tests/e2e/tasks.spec.ts
```

Suggested commit — `feat(ui): shared controls (FE-02)`. Record the result in [progress](../PROGRESS.md).
