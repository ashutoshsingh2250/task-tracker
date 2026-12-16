# Shared component contracts

Extend existing named exports first. Props below describe the minimum behavior for new uses. Keep current callers compatible. Keep data fetching and authorization in features.

| Pattern | Inputs and behavior |
|---|---|
| AppShell, Sidebar, Topbar, MobileNav | Shared filtered destinations, current path, collapse preference, account actions. Use aria-current. |
| Breadcrumbs, PageHeader | Parent links, title, optional context, actions. Preserve before and id props. |
| Panel, Section, Divider, Toolbar | Named heading and children, optional actions. Only visually distinct work gets a panel. |
| Button, ActionLink, IconButton | Keep primary, quiet, danger. Add secondary and pending states. Default button type stays button. Use links for navigation. |
| DropdownMenu, CommandPalette | Named trigger, filtered items, keyboard selection and Escape. Search only visible destinations. |
| FormField, Input, Select, Textarea, Checkbox, Switch, DateField | Stable id, translated label, optional hint and error, native props and described-by linkage. Preserve native form submission. |
| Tabs, SegmentedControl | Selected key, named choices and change callback. Use links for route changes, pressed buttons for toggles and tab semantics only for real panels. |
| DataTable, TableFrame, Pagination | Named scroll region, scoped headings, row key, sticky header, cursor load callback and loading state. |
| FilterBar | Query, filters, reset callback, one state shared with the mobile sheet. |
| StatusBadge, Avatar, ProgressBar | Real label, semantic tone, initials fallback and accessible progress only with known totals. |
| Feedback, Alert, Toast, Skeleton, EmptyState | Keep existing status/error/empty tones. Optional action, persistent errors, no duplicate announcements. Hide decorative skeletons. |
| Dialog, Drawer, BottomSheet, ConfirmDialog | Shared modal base with open state, title, close callback, initial focus, return focus and pending guard. Name the destructive action and affected record. |
| SlideTrack, ShiftTimeline, PunchStatus, SyncIndicator | Reuse existing track, timeline and queue. Consume current state and callbacks. No duplicated clocks, submissions or offline stores. |

Example composition for Tasks — PageHeader with ActionLink, FilterBar with view links, then one of Skeleton, Feedback, EmptyState or results with Pagination. When filters hide all matches, offer reset. When the collection is empty, offer an authorized creation action.
