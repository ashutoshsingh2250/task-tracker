# FE-16 — Organization

/admin/org

Start after [FE-15](FE-15-people.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `features/org/org-admin-screen.tsx`
- `features/org/org-tree.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Expandable hierarchy / selected unit editor | Parent trail / children / edit view |

## Work in order

1. Present legal entities, sites, departments and teams in a navigable hierarchy. Use native disclosure controls and named actions.
2. Show parent context and relevant fields alongside the selected unit. Preserve the user's location after create or edit.
3. Explain locked site timezone, hierarchy and in-use restrictions using server feedback. Keep tenant and scope checks intact.

## Acceptance

- [ ] Verify deep branches, duplicate names, keyboard expansion, unit creation and blocked deactivation. No horizontal page scroll.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/smoke.spec.ts
```

Suggested commit — `feat(ui): organization (FE-16)`. Record the result in [progress](../PROGRESS.md).
