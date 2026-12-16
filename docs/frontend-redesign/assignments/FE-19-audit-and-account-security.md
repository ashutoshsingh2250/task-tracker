# FE-19 — Audit and account security

/admin/audit /security/mfa

Start after [FE-18](FE-18-workspace-configuration.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `components/workspaces/audit-screen.tsx`
- `features/auth/components/mfa-enrollment-form.tsx`
- `components/mfa-management-link.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Audit filters / event table / disclosure, separate MFA steps | Event summary / expanded changes, separate MFA flow |

## Work in order

1. Keep audit filters, chronological rows and cursor paging. Show redacted before and after data through accessible disclosures. Preserve requester-only export behavior.
2. Keep MFA enrollment separate from tenant administration. Explain enrollment, verification and recovery in sequence with explicit next actions.
3. Never persist secrets or include real recovery codes, QR payloads or signed links in screenshots or progress notes.

## Acceptance

- [ ] Verify cursor loading, CSV job states, redaction, MFA enrollment and invalid verification. Use synthetic secrets in fixtures.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/audit.spec.ts tests/e2e/smoke.spec.ts
```

Suggested commit — `feat(ui): audit and account security (FE-19)`. Record the result in [progress](../PROGRESS.md).
