# FE-21 — Language support

All pages including sign-in and offline fallback

Start after [FE-20](FE-20-tenant-onboarding.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `i18n/config.ts`
- `i18n/request.ts`
- `app/layout.tsx`
- `components/app-providers.tsx`
- `messages/en.json`
- `messages/hi.json`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Account language selector / localized controls | Sign-in and account language choices / wrapping labels |

## Work in order

1. Repair the known damaged Hindi text across navigation and leave. Compare keys, ICU variables and plurals. Scan all visible text including accessible names and server error mapping.
2. Use a validated en or hi preference cookie for the browser, with existing English default. Switch through a server action and refresh translated output. Keep tenant configuration separate. Respect Next cache boundaries and verify production rendering.
3. Synchronize html lang, next-intl, dates and number formatting. Avoid remounting offline queue state. Use Hindi fallback font metrics and check clipped marks.

## Acceptance

- [ ] Test reload, invalid cookie, page navigation, mixed-script names, offline fallback and no question-mark corruption. Verify no cross-session cached translations. Record Task 17 evidence separately.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/app-shell.spec.ts tests/e2e/smoke.spec.ts tests/e2e/leave.spec.ts
```

Suggested commit — `feat(ui): language support (FE-21)`. Record the result in [progress](../PROGRESS.md).
