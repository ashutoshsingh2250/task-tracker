# Responsive behavior

| CSS width | Navigation | Gutter |
|---|---|---|
| 360–639 | 56px bottom bar with icon and visible label for Today, Tasks, Leave, More | 16px |
| 640–1023 | Topbar with modal navigation drawer | 24px |
| 1024–1279 | Compact rail by default, expandable | 24px |
| 1280–1599 | Full rail by default | 32px |
| 1600–2560 | Full rail with constrained content | 32px |

Honor explicit desktop collapse preference. Reserve bottom nav height plus safe-area inset and scrolling clearance. Support virtual keyboards and dynamic viewport height. On phones put secondary filters in a sheet and complex editing in a full-height view. Maintain field state through resize. Use readable stacked rows for ordinary lists and locally scrollable semantic tables for reports and registers. Do not hide essential information or actions at a breakpoint.
