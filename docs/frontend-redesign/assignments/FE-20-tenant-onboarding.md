# FE-20 — Tenant onboarding

/operator /today and invitation entry

Start after [FE-19](FE-19-audit-and-account-security.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `app/operator/page.tsx`
- `components/workspaces/setup-checklist.tsx`
- `features/attendance/today-screen.tsx`
- `features/auth/components/password-reset-form.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Operator directory + provision form / separate admin progress line | Connect / provision / lock, admin next step |

## Work in order

1. Keep the operator page isolated from tenant navigation. Distinguish connection, workspace selection, provisioning, invitation outcome and lock controls.
2. Show the first admin a compact progress line with direct links to site, active geofence, shift, ten team members and active assignment. Derive completion from existing data.
3. Retain invitation setup and distinguish invitation queueing from delivery. Preserve loopback-only access and credential handling. No public signup.

## Acceptance

- [ ] Verify connection and lock, provision failure, invitation reset, partial setup and completion only after the actual conditions. Never send real invitations from fixtures.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/operator.spec.ts tests/e2e/app-shell.spec.ts tests/e2e/smoke.spec.ts
```

Suggested commit — `feat(ui): tenant onboarding (FE-20)`. Record the result in [progress](../PROGRESS.md).
