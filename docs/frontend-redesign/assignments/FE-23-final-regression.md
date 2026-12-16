# FE-23 — Final regression

All routes

Start after [FE-22](FE-22-responsive-and-accessibility-review.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [shared components](../COMPONENT-LIBRARY.md) and [layout](../LAYOUT-SYSTEM.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `playwright.config.ts`
- `components/app-navigation.ts`
- `app/layout.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Before and after by journey / evidence index | Equivalent phone states / remaining issues |

## Work in order

1. Reconcile every route against FE-00. Exercise employee sign-in through punch and leave, manager review, admin setup and isolated operator workflows.
2. Run full verification. Separate mocked browser evidence from authorized disposable integration checks. Confirm no generated client or API pin drift. Check changed commits and CI.
3. Record results, outstanding risks, comparison captures and rollback commit per batch. Report unresolved issues with reproduction steps. Leave owner review and Phase 1 sign-off to the owner.

## Acceptance

- [ ] Every assignment has evidence or a named blocker. Do not mark verified with failing checks or claim deployment, pilot or PWA acceptance.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/app-shell.spec.ts tests/e2e/smoke.spec.ts tests/e2e/tasks.spec.ts tests/e2e/leave.spec.ts tests/e2e/timesheets.spec.ts tests/e2e/operator.spec.ts
```

Suggested commit — `feat(ui): final regression (FE-23)`. Record the result in [progress](../PROGRESS.md).
