# FE-14 — Admin navigation

/admin and admin subroutes

Start after [FE-13](FE-13-notifications.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `components/workspaces/admin-screen.tsx`
- `components/app-navigation.ts`
- `components/app-shell.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Admin index / grouped links with concise descriptions | Admin / grouped destination rows / back link |

## Work in order

1. Group workspace, organization, people, attendance, task configuration and security. Render permission-filtered items only. Drop empty groups.
2. Use the existing destination model. Link to the existing settings sections and authorized leave administration without creating unimplemented routes. Use compact local navigation on detail pages.
3. Keep Admin selected on nested pages. Account security stays reachable outside admin. Provide a meaningful restricted state.

## Acceptance

- [ ] Compare employee, site admin, manager and tenant admin destinations and direct URLs. Check mobile More and keyboard back navigation.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/app-shell.spec.ts
```

Suggested commit — `feat(ui): admin navigation (FE-14)`. Record the result in [progress](../PROGRESS.md).
