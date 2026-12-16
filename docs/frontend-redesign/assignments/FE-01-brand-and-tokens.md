# FE-01 — Brand and tokens

All layouts

Start after [FE-00](FE-00-visual-baseline.md) is verified. Read [execution rules](../LUNA-INSTRUCTIONS.md) and [design system](../DESIGN-SYSTEM.md). Read [brand](../BRAND-IDENTITY.md), [type](../TYPOGRAPHY.md), [icons](../ICONOGRAPHY.md) and [colors](../COLOR-TOKENS.md).

## Entry points

Paths are relative to the frontend repository. Follow the current route imports before editing.

- `app/globals.css`
- `app/layout.tsx`
- `lib/theme.ts`
- `components/theme-toggle.tsx`

## Wireframes

Read each row from the top of the screen down. Use 32px desktop gutters and 16px mobile gutters. See the [reference sheet](../references/workline.html).

| Desktop | Phone |
|---|---|
| Wordmark / typography samples / semantic colors | 24px mark / compact heading / numerals |

## Work in order

1. Implement the palette and spacing as CSS variables with Tailwind aliases. Map existing paper, surface, signal and status names during migration. Separate foreground on primary from normal ink.
2. Load Manrope, Inter and Noto Sans Devanagari through next/font. Add original mark, wordmark, monochrome and favicon sources. Register named icons per ICONOGRAPHY.
3. Keep first-paint theme initialization and persisted preference. Check every legacy signal usage including slider text before changing its alias. Document the new visual preference in DECISIONS.

## Acceptance

- [ ] Reload both themes without a flash. Verify Hindi glyphs, tabular time, contrast pairs and brand legibility at 16px and 32px.
- [ ] Check loading, error, empty and restricted states where applicable. Keep real API contracts, current permission checks and existing navigation. Localize all changed labels, hints and accessible names in English and Hindi.
- [ ] Compare desktop and mobile at the same data state. Record findings using [visual QA](../VISUAL-QA.md).
- [ ] Start with the relevant existing Playwright suites below. Add focused missing coverage for changed behavior, then apply the full verification rules.

```sh
npm run test:e2e -- tests/e2e/app-shell.spec.ts
```

Suggested commit — `feat(ui): brand and tokens (FE-01)`. Record the result in [progress](../PROGRESS.md).
