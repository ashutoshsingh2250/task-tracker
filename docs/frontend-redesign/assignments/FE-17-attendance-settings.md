# FE-17 — Attendance settings

/admin/settings /admin/shifts /admin/holidays

Start after [FE-16](FE-16-organization.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `features/org/admin-config-screen.tsx`
- `features/org/geofence-map-picker.tsx`
- `components/workspaces/shifts-admin-screen.tsx`
- `components/workspaces/holidays-admin-screen.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Site selector / policy or map + form / assignment list | Site / summary / focused edit surface |

## Work in order

1. Group tenant policy and site overrides distinctly. Keep selected site visible and label inherited settings accurately. Coordinate shared settings markup with FE-18.
2. Keep the map, keyboard picker and numerical coordinates equivalent. Preserve radius validation, geofence protection and confirmation. Use a scrollable modal with visible actions.
3. Align shift times, breaks and assignments. Preserve invited employee selection and holiday scope, paging and removal. Expose only supported operations.

## Acceptance

- [ ] Verify keyboard and pointer geofence paths, policy override, shift assignment, holiday CRUD and dialog focus restoration.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/admin-config.spec.ts tests/e2e/shifts-setup.spec.ts tests/e2e/holidays-admin.spec.ts
```

Suggested commit — `feat(ui): attendance settings (FE-17)`. Record the result in [progress](../PROGRESS.md).
