# FE-03 — Application shell

/ /more and authenticated layout

Start after [FE-02](FE-02-shared-controls.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `components/app-shell.tsx`
- `components/app-navigation.ts`
- `components/authenticated-session.tsx`
- `components/workspaces/more-screen.tsx`
- `components/mfa-management-link.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| 248px rail / 64px topbar / breadcrumb + main | Brand + bell + account / content / four tabs |

## Work in order

1. Group permitted destinations under Work, Management and Administration. Reuse existing permission selectors. Show workspace identity only from authorized data. Preserve the session wrapper, skip link and root redirect.
2. Add persisted 248/72 rail toggle and tablet drawer. Build local destination search over the same filtered links. Put theme, security and sign-out in the account menu. Keep More active on nested destinations.
3. Use Today, Tasks, Leave, More on mobile. Give the selected destination a short inset bar, icon and text. Keep operator and anonymous pages outside this shell.

## Acceptance

- [ ] Check self-only, manager and admin visibility, keyboard search, Escape, nested routes, reload, offline Today, sign-out and safe-area clearance.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/app-shell.spec.ts tests/e2e/smoke.spec.ts
```

Suggested commit — `feat(ui): application shell (FE-03)`. Record the result in [progress](../PROGRESS.md).
