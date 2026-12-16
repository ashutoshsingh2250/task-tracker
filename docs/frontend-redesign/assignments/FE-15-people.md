# FE-15 — People

/admin/users

Start after [FE-14](FE-14-admin-navigation.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `features/users/users-admin-screen.tsx`
- `features/users/deactivate-dialog.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Search + invite / staff table / profile drawer | Search / identity rows / profile editor |

## Work in order

1. Align name, placement, status and actions. Group identity, reporting line and employment fields. Keep scoped projections private.
2. Make upload, dry run, review and apply a step sequence. Preserve server-generated error downloads, plan expiry and all-or-nothing apply.
3. Keep invitation, resend, deactivation, reassignment and reactivation feedback near the target user. Explain server blockers without discarding choices.

## Acceptance

- [ ] Check pagination, invite, restricted fields, required reassignment, invalid CSV, report download and successful import.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/users-admin.spec.ts
```

Suggested commit — `feat(ui): people (FE-15)`. Record the result in [progress](../PROGRESS.md).
