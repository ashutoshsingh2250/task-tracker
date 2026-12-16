# FE-18 — Workspace configuration

/admin/settings /admin/task-statuses /admin/roles

Start after [FE-17](FE-17-attendance-settings.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `features/org/admin-config-screen.tsx`
- `components/workspaces/task-statuses-admin-screen.tsx`
- `components/workspaces/roles-admin-screen.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Settings categories / constrained editor / action footer | Section selector / grouped fields / save |

## Work in order

1. Group branding, locale, timezone and session settings. Keep password policy informational. Preserve existing upload restrictions and locked timezone responses.
2. Display one consistent human-readable ordering convention, converting to the API position convention only at the boundary. Preserve inactive status history and separate active cache keys.
3. Group role permissions by domain and keep scope visible. Keep fixed system roles read-only. Avoid exposing controls solely from a broad navigation permission.

## Acceptance

- [ ] Verify logo failure, settings save, status reorder and conflict, read-only roles and restricted grants. Recheck FE-17 tabs.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/admin-config.spec.ts tests/e2e/task-statuses-admin.spec.ts tests/e2e/smoke.spec.ts
```

Suggested commit — `feat(ui): workspace configuration (FE-18)`. Record the result in [progress](../PROGRESS.md).
