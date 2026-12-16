# Workline design system

Use [semantic tokens](COLOR-TOKENS.md), [type](TYPOGRAPHY.md), [icons](ICONOGRAPHY.md) and [layout](LAYOUT-SYSTEM.md). Use one primary task per working area. Start with the page title, contextual facts and the most useful action. Place controls close to the data they govern. Use whitespace before adding another separator.

| Property | Values |
|---|---|
| Spacing in px | 4, 8, 12, 16, 20, 24, 32, 40, 48 |
| Controls / panels / dialogs / status | 7 / 10 / 14 / 5px radius |
| Track | Fully rounded |
| Border | 1px divider, stronger interactive boundary |
| Control and touch size | At least 44×44px |
| Data rows | 48px standard, 56px two-line minimum, grow for wrapping |
| Panel padding | 16px phone, 24px desktop |
| Elevation | Only menus and overlays, 0 8px 24px at 12% ink |
| Timing | 150ms hover, 200ms disclosure, existing 300ms track confirmation |

Map tokens once in globals and Tailwind. Keep native semantics and one style source per primitive. Use logical properties. Prefer shared styles over scattered arbitrary values. See [components](COMPONENT-LIBRARY.md) and [accessibility](ACCESSIBILITY.md).
