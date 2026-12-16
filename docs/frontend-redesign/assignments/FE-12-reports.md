# FE-12 — Reports

/reports

Start after [FE-11](FE-11-team-attendance.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `components/workspaces/reports-screen.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Report + filters + export / full-width results / jobs | Report picker / filter sheet / scrollable results |

## Work in order

1. Give all seven reports a shared toolbar. Show applicable filters and current context. Move schedule management and export history below results or into an accessible disclosure.
2. Use semantic tables with sticky headings, aligned numbers and local scrolling. Preserve server-supplied headings and available context. Avoid invented metrics.
3. Group CSV, XLSX and PDF actions. Show pending, ready, failed and expired download states from existing responses. Preserve schedule create and cancellation.

## Acceptance

- [ ] Verify each report selection, representative filters, keyboard table scroll, export polling and schedule lifecycle. Add missing report coverage beyond the shell fixture.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/app-shell.spec.ts
```

Suggested commit — `feat(ui): reports (FE-12)`. Record the result in [progress](../PROGRESS.md).
