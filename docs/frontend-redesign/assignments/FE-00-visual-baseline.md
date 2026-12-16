# FE-00 — Visual baseline

All routes

Start here. No prerequisite. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Use the [capture matrix](../VISUAL-QA.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `playwright.config.ts`
- `components/app-navigation.ts`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Route × role × state, desktop capture | Same fixture at 390 and 360, record tab coverage |

## Work in order

1. Record git heads, browser, locale, theme, time zone and fixture IDs. Enumerate tracked page.tsx entries and follow imports. Map every route to a permitted persona and its real entry point.
2. Use the existing Playwright fixtures in an isolated browser context with service workers blocked except for offline checks. Capture the current state before changing styles. Save anonymized captures outside Git and link the evidence index from PROGRESS.
3. Record measured defects by route and severity. Separate missing data in fixtures from product failures. Do not change production UI in this assignment.

## Acceptance

- [ ] All 30 current page entries accounted for including the root redirect. Include populated and empty Today, Tasks and Leave plus a restricted admin view. Document any unverified states.
- [ ] Record existing errors, loading, empty and restricted states, including damaged translations. Do not fix them in the baseline.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/app-shell.spec.ts tests/e2e/smoke.spec.ts
```

Suggested commit — `docs: visual baseline (FE-00)`. Record the result in [progress](../PROGRESS.md).
