# Verification and evidence

Use identical synthetic data, clock, locale, timezone, viewport and theme for before and after. Record the actual route, role, fixture and source SHA. Wait for fonts and stable rendering. Never commit private screenshots. Store approved sanitized captures with the evidence index or point to a durable project artifact. Keep mock evidence separate from live integration results.

| Coverage | Cases |
|---|---|
| Viewports | 360×800, 390×844, 768×1024, 1024×768, 1366×768, 1440×900, 1920×1080, 2560×1440 |
| Roles | Employee, Manager, Site Admin, HR Admin, Tenant Admin, isolated operator and anonymous visitor where relevant |
| Appearance | Light and dark, en and hi, long names and mixed scripts |
| Data | Empty, populated, paginated, loading, failed, permission-restricted, stale and offline where supported |
| Input | Keyboard, pointer, touch, reduced motion, screen reader spot checks, 200% zoom |

For each UI change inspect phone and desktop with representative populated and failure states. During FE-22 cover every route at phone and desktop and exercise each distinct layout at all widths including 639/640, 1023/1024 and 1279/1280 transitions. Check scrollWidth against clientWidth, actual overlap, focus visibility, contrast and clipping. Use [accessibility](ACCESSIBILITY.md) and [visual review](ANTI-TEMPLATE-RULES.md). Record missing device coverage.

For code assignments use the frontend runbook and run these separately in the frontend repository. Run Playwright against the intended build and avoid a stale dev server. FE-00 is observation and documentation only.

```sh
npm run lint
npm run typecheck
npm run test
npm run build
npm run api:verify
npm run test:e2e
git diff --check
```

Check staged diffs, API pin and generated client integrity and the matching main CI. The earlier baseline was 96 unit and 102 Playwright cases. Preserve behavior and report current counts. Add assertions for changed states, UTF-8 damage, key parity and critical journeys. Avoid accepting snapshots without inspection.

Evidence row format — assignment / app SHA / route / role / fixture / viewport / locale / theme / observed result / capture link / open issue. Record skipped checks explicitly.
