# FE-04 — Authentication

/t/[slug]/login, /login/reset and /login/mfa under the tenant prefix, /t/[slug]/consent

Start after [FE-03](FE-03-application-shell.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `app/t/[slug]/login/page.tsx`
- `features/auth/components/login-form.tsx`
- `features/auth/components/password-reset-form.tsx`
- `features/auth/components/mfa-verification-form.tsx`
- `features/auth/components/consent-form.tsx`
- `components/password-input.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| 40% navy line illustration / 400px form | Mark / tenant / form / recovery |

## Work in order

1. Remove hard-coded Pune Plant details and promotional filler. Use a decorative original SVG shift line. Keep real tenant slug and invitation context visible.
2. Align inputs, password visibility, submit and recovery. Place field errors beside inputs and announce form errors. Carry the same structure through reset, MFA and consent.
3. Preserve generic failures, OTP handling, safe return paths and authentication boundaries. Hide decorative artwork on small screens.

## Acceptance

- [ ] Exercise invalid credentials, invite, reset 202, MFA, consent, safe redirect and mobile keyboard. No fabricated workspace identity.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/smoke.spec.ts
```

Suggested commit — `feat(ui): authentication (FE-04)`. Record the result in [progress](../PROGRESS.md).
