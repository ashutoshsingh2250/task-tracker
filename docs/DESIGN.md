# DESIGN.md: Visual Direction for Task Tracker

Agents building UI MUST read this file before writing any component or CSS. The goal is an interface that feels made for a working day on a shop floor, a site, or an office desk, and that does not look like a generic SaaS template.

## 1. The Subject

Task Tracker is used by people who start and end a shift, move between sites, and need to know what is due next. Most users open it on a phone, with one hand, in bright light or on a loading dock. Managers open it on a laptop, late in the day, to see who is on site and what slipped.

Two jobs follow from that:

- **Record the moment.** Check-in and check-out must feel deliberate, be impossible to hit by accident, and confirm clearly what was recorded and where.
- **Read the day at a glance.** Attendance is a timeline and tasks are a queue. Both should be readable in a second, without decoding icons or cards.

## 2. Concept: "Shift Ledger"

The interface borrows from a site logbook: ruled lines, clear columns, times that line up, and a single heavy control for the action that matters. It is modern in execution (fluid layout, precise motion, dark mode) but it keeps the discipline of a logbook.

The one memorable element is the **slide-to-punch track**. Check-in and check-out are a long, weighted track the user drags to the end. It protects against accidental punches (a real problem with tap buttons in pockets and bags), it gives a physical feel, and it is the only place in the product where the design is loud. Everything else stays quiet.

## 3. Palette

Six named values. Light theme is the default; dark theme is required.

| Token | Light | Dark | Use |
|---|---|---|---|
| `paper` | `#E9EDF2` | `#0E1420` | App background |
| `surface` | `#F7F9FB` | `#161E2D` | Panels, rows, sheets |
| `ink` | `#131B2B` | `#E8EDF5` | Primary text and rules |
| `ink-muted` | `#5B6578` | `#8D98AC` | Secondary text, timestamps |
| `rule` | `#C9D1DD` | `#2A3547` | Hairline dividers and table lines |
| `signal` | `#FFB020` | `#FFB020` | The punch track, primary actions, active state |

Supporting status colors, used only for meaning, never for decoration:

- `in-field` `#1F7A5C` (checked in, on time)
- `late` `#B5530F` (late or early out)
- `flagged` `#B3261E` (flagged punch, needs review)

Rules for color:

- `signal` appears in at most two places on any screen. If it appears in more, the screen has no focus.
- No gradients anywhere. No gradient text.
- No pure black (`#000`) or near-black tinted greys for dark mode. Use `ink` values above.
- Status colors always pair with a word or shape, so colorblind users are not reliant on hue alone.

## 4. Typography

Two families, clearly distinct, with a fixed scale.

- **Display and headings:** Schibsted Grotesk, weights 600 and 700, tight tracking (-0.02em). It is a grotesque with real character at large sizes. Use it for screen titles and the big time readout.
- **Interface and body:** Instrument Sans, weights 400, 500, 600. Use tabular figures (`font-variant-numeric: tabular-nums`) for every time, count, and amount so columns align without a monospace face.
- **Hindi (Devanagari):** Noto Sans Devanagari, as the second font in both stacks. Neither family above has Devanagari glyphs, so the browser uses Noto for Hindi text and keeps the primary face for Latin text and numerals.

Scale (rem, base 16px): 0.75 (meta), 0.875 (secondary), 1 (body), 1.25 (section), 1.75 (screen title), 3.5 (time readout on the attendance screen).

Rules:

- Sentence case everywhere. No all-caps labels, no letter-spaced eyebrow labels above headings.
- Do not accent a single word in a headline with italic, color, or weight.
- Line length under 75 characters for body copy.
- Do not add decorative labels above headings. A heading is enough.
- Times are shown as `09:12` with a 24-hour default. Offer 12-hour in settings. Dates use the site's timezone and are written out in short form (`Tue 2 Dec`).

## 5. Layout

Left-aligned throughout. No centered hero sections. Content begins at the top-left and the eye follows the page down.

### 5.1 Desktop (over 1024 px): ledger with a side rail

```
┌────────┬──────────────────────────────────────────────────────┐
│ Rail   │ Today, Tue 2 Dec, Pune Plant 2                       │
│        ├──────────────────────────────────────────────────────┤
│ Today  │ Attendance                  │ My tasks               │
│ Tasks  │ 09:12  ─── in ───▶          │ ─────────────────────── │
│ Leave  │ ▮▮▮▮▮▮▮▮▮░░░░░░░░░░░░       │ Fix conveyor log  Due 16:00 │
│ Team   │ 07 ─── 09 ─── 13 ─── 17      │ Stock count       Due 18:00 │
│ Reports│                             │ Shift handover    Done      │
│ Admin  │ ◀━━━━━━━ Slide to check out ━━━━━━━▶                     │
└────────┴──────────────────────────────────────────────────────┘
```

- The rail is text with a 2 px `signal` bar on the active item. No icons-only rail.
- Attendance and tasks sit side by side. Both are dense lists separated by a `rule` line, not cards.

### 5.2 Mobile (under 640 px): one column, thumb-reachable actions

```
┌───────────────────────────┐
│ Tue 2 Dec, Pune Plant 2   │
│                           │
│ In since 09:12            │
│ 07 ──── 09 ──── 13 ──── 17│
│     ▮▮▮▮▮▮▮▮▮░░░░░░░░░░   │
│                           │
│ Today                     │
│ Fix conveyor log   16:00  │
│ Stock count        18:00  │
│ ──────────────────────    │
│ ◀━━ Slide to check out ━▶ │
├───────────────────────────┤
│ Today  Tasks  Leave  More │
└───────────────────────────┘
```

- The slide track sits above the bottom tab bar, within the bottom third of the screen.
- Tab bar: four items, text labels always visible.

### 5.3 Attendance timeline

Each day is a horizontal bar. The shift window is a filled `ink-muted` band at low contrast. Punches are vertical ticks: `in-field` for check-in, `ink` for check-out, `flagged` with a small square for flagged punches. Late arrivals show a `late` tick. Hover or focus on a tick reveals time, location accuracy, and status in a plain text panel.

### 5.4 Tables and lists

- Use real `<table>` markup for registers and reports, with sticky headers and tabular numerals.
- Rows separated by `rule` lines. No zebra striping. No row shadows.
- Radius: 2 px on panels and inputs. The slide track is the only fully rounded element.

## 6. The Slide Track (Punch Control)

Specification:

1. The track is 56 px tall on mobile and 64 px on desktop, full width of its container, with a fully rounded end cap.
2. The handle is `signal` with `ink` text. The track background is `surface` with a `rule` border.
3. Dragging past 85% of the track completes the action. Releasing earlier snaps back.
4. On completion, the handle locks, the label changes to "Checking in…", and the track shows a single fill sweep (300 ms, ease-out). When the server confirms, the label reads "Checked in at 09:12, Pune Plant 2" and the track resets with a short fade.
5. If location is unavailable, the track is disabled and the message beneath it explains the fix: "Turn on location for this browser, then try again." It does not say "Error".
6. Keyboard: the track is focusable. Arrow keys move it, Enter confirms. Screen readers announce "Check in, slider. Double tap and drag or use arrow keys."
7. Reduced motion: the sweep is replaced by an instant state change.
8. Offline: the track still completes. The status line changes to "Saved on this phone. Will sync when you're online."

## 7. Motion

Motion is rare and always answers an action.

- Allowed: slide track feedback, expanding a task row to show detail, toast confirmation after a save, the timeline tick appearing after a punch.
- One page-load sequence is allowed on the Today screen: the timeline bar fills from left to right over 400 ms. Nothing else animates on load.
- Forbidden: fade-and-slide-up on every section, hover lifts on cards, parallax, looping animations, animated gradients.
- Durations: 150 ms for hover and focus states, 300 ms for state changes, 400 ms maximum for any single transition.

## 8. Copy

Interface copy is part of the design. Keep it plain, active, and consistent.

- Actions use verbs and keep their name through the flow. The button "Check in" produces the toast "Checked in at 09:12, Pune Plant 2." The button "Save changes" produces "Changes saved."
- Errors say what happened and what to do next, in the interface's voice. Do not apologize. Do not say "Oops".
  - Good: "Location is off. Turn it on in browser settings to check in."
  - Bad: "Something went wrong. Please try again later."
- Empty states invite action. "No tasks due today. Add a task." not "You're all caught up!"
- Use "you" for the signed-in user and the user's name for other people.
- No emoji in product copy.
- No middle-dot separators. Use commas or a line break.
  - Good: "Tue 2 Dec, Pune Plant 2"
  - Good: "Checked in at 09:12, Pune Plant 2"
- No "→" appended to links or buttons.
- Words like "Dashboard", "Insights", "Synergy", and "Seamless" do not appear in the UI.

## 9. Things to Avoid

These are the recognizable AI-generated and template defaults. Do not use them unless the owner asks for them.

- Cream background with a serif headline and terracotta accent.
- Near-black background with a single acid-green or neon accent.
- Broadsheet layouts with dense newspaper columns.
- Identical rounded cards with soft grey shadows, chopped into grids of icon, title, and two lines of text.
- Gradient washes, gradient text, glassmorphism, and blurred blobs behind content.
- Eyebrow labels in tracked-out uppercase above every heading.
- Numbered markers (01, 02, 03) unless the content is truly a sequence.
- Middle-dot meta lines and "WORD: fragment" labels.
- Default shadcn/ui or Material styling used without customization.
- Inter, Roboto, or system-ui as the only typeface.
- Centered hero sections with a big headline, subtitle, and two buttons on the Today screen.
- Stat cards with a big number, a small label, and a green up-arrow on every dashboard.

## 10. Quality Floor (Non-Negotiable)

- Works from 360 px wide to 2560 px wide.
- Every interactive element has a visible focus ring using `signal` at 2 px offset.
- Contrast meets WCAG 2.1 AA for text (4.5:1) and UI components (3:1). Check both themes.
- Touch targets are at least 44 by 44 px.
- `prefers-reduced-motion` is respected everywhere.
- Right-to-left layout is not required in Phase 1, but no layout should use physical left and right properties where logical ones (`inline-start`, `inline-end`) work. This keeps a later RTL pass cheap.

## 11. Implementation Notes for Agents

- Define every token above as a CSS custom property on `:root` and a `[data-theme="dark"]` override. Tailwind theme values reference these variables. Do not hard-code hex values in components.
- Keep component styles in one place per component. Watch CSS specificity when adding padding or margins between sections.
- Build the slide track as its own component in `task-tracker-frontend/components/slide-track`, with unit tests for threshold, keyboard, and reduced-motion behavior.
- Before shipping a screen, compare it against Section 9. If any element matches a listed default, change it and note the change in the PR.
