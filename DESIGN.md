---
version: alpha
name: Bệnh Viện Hồng Ngọc Ver2
description: Clinical operations, pharmacy FEFO, and billing dashboard design system anchored by a deep maritime navy navigation rail, cool light canvas, white cards, and cobalt primary actions.
colors:
  canvas-ground: "#f6f5fa"
  surface-card: "#ffffff"
  sidebar-navy: "#152849"
  sidebar-active: "#274470"
  sidebar-accent: "#4e84ed"
  sidebar-counter: "#3e588b"
  sidebar-ink: "#c1d1eb"
  ink-primary: "#141f35"
  ink-secondary: "#4b5874"
  ink-muted: "#5c6882"
  border-subtle: "#e6e8f0"
  brand-primary: "#3166db"
  brand-primary-hover: "#2554c2"
  brand-primary-active: "#1e46a8"
  status-info-bg: "#ecf4fd"
  status-info-fg: "#2554c2"
  status-clinical-bg: "#f1effe"
  status-clinical-fg: "#6d4aff"
  status-warning-bg: "#fef4eb"
  status-warning-fg: "#b45309"
  status-danger-bg: "#fff2f1"
  status-danger-fg: "#c5283d"
  status-success-bg: "#eaf8ef"
  status-success-fg: "#158058"
typography:
  sans:
    fontFamily: Be Vietnam Pro
  mono:
    fontFamily: JetBrains Mono
  page-title:
    fontFamily: Be Vietnam Pro
    fontSize: 30px
    lineHeight: 36px
    fontWeight: 700
    letterSpacing: -0.025em
  kpi-figure:
    fontFamily: Be Vietnam Pro
    fontSize: 28px
    lineHeight: 34px
    fontWeight: 700
    letterSpacing: -0.02em
  section-title:
    fontFamily: Be Vietnam Pro
    fontSize: 17px
    lineHeight: 24px
    fontWeight: 600
    letterSpacing: -0.01em
  body:
    fontFamily: Be Vietnam Pro
    fontSize: 14px
    lineHeight: 21px
    fontWeight: 400
    letterSpacing: 0em
  caption:
    fontFamily: Be Vietnam Pro
    fontSize: 13px
    lineHeight: 19px
    fontWeight: 400
    letterSpacing: 0em
  eyebrow:
    fontFamily: Be Vietnam Pro
    fontSize: 11px
    lineHeight: 16px
    fontWeight: 600
    letterSpacing: 0.08em
  record-id:
    fontFamily: JetBrains Mono
    fontSize: 13px
    lineHeight: 18px
    fontWeight: 600
    letterSpacing: 0em
rounded:
  control: 10px
  chip: 10px
  card: 14px
  pill: 9999px
spacing:
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
  sidebar-width: 256px
  topbar-height: 64px
---

## Overview

Bệnh Viện Hồng Ngọc Ver2 is an internal hospital operations dashboard covering patient reception, clinical encounters, FEFO pharmacy inventory, and BHYT billing. The interface pairs a persistent dark navy navigation rail with a cool light workspace canvas and crisp white data cards to support fast daily clinical scanning.

## Colors

- Use `{colors.sidebar-navy}` exclusively for the left navigation rail; reserve `{colors.sidebar-active}` and `{colors.sidebar-accent}` for the currently active route.
- Paint the main workspace with `{colors.canvas-ground}` so `{colors.surface-card}` containers separate cleanly through contrast and `{colors.border-subtle}` hairlines rather than heavy shadows.
- Reserve `{colors.brand-primary}` for primary creation CTAs, active focus rings, and text links; never apply it as a full card background.
- Pair every semantic status tint background with its matching foreground token (`status-info-*`, `status-clinical-*`, `status-warning-*`, `status-danger-*`, `status-success-*`) to maintain at least 4.5:1 WCAG AA contrast for all readable text.
- Use `{colors.ink-muted}` as the lightest permissible text color on light surfaces; do not drop captions or table headers below 4.5:1 contrast.

## Typography

- Use `{typography.sans.fontFamily}` for all Vietnamese UI copy so stacked diacritics remain legible across headings, pills, and dense tables.
- Apply `font-variant-numeric: tabular-nums` to all `{typography.kpi-figure}`, dates, stock counts, and VND currency figures so columns align vertically.
- Use `{typography.record-id}` for encounter codes, prescription IDs, and pharmacy lot numbers so staff can scan identifiers without confusing `0`/`O` or `1`/`l`.
- Apply uppercase transformation only to `{typography.eyebrow}` section labels and table column headers.

## Layout

- Use a fixed two-column desktop App Shell: a persistent left rail at `{spacing.sidebar-width}` and a fluid content column topped by a `{spacing.topbar-height}` sticky header bar.
- Organize the overview workspace in three horizontal bands: page header with a single primary CTA on the right, a 4-column equal-width KPI strip, and a 2-column asymmetric analytics/activity row (~62% recent operational table, ~38% live financial or pharmacy summary).
- Wrap all data tables in horizontal scroll containers below desktop breakpoints so columns never clip or force page-wide horizontal overflow.
- Keep interactive touch and click targets at least 40px tall on desktop and 44px on touch viewports.

## Elevation & Depth

- Default cards sit flat on `{colors.canvas-ground}` with a 1px `{colors.border-subtle}` border and minimal ambient shadow; avoid dramatic drop shadows on data containers.
- Apply soft tinted elevation only to the primary CTA button and floating overlays (popovers, modals, toasts).
- Gate hover elevation and surface tint shifts behind `@media (hover: hover) and (pointer: fine)` to avoid sticky hover artifacts on touch screens.

## Shapes

- Apply `{rounded.card}` to KPI cards, table panels, and modals.
- Apply `{rounded.control}` to primary/secondary buttons, form inputs, and sidebar navigation items, and `{rounded.chip}` to 38–40px semantic icon tiles inside KPI cards.
- Apply `{rounded.pill}` to all status badges, sidebar numeric counters, and user avatars.

## Components

- **Sidebar Navigation:** Group routes under uppercase `{typography.eyebrow}` headings. Highlight the active item with `{colors.sidebar-active}` fill and a 3.5px left `{colors.sidebar-accent}` indicator bar. Display numeric counts in `{colors.sidebar-counter}` pills and low-stock alerts as a single amber indicator dot.
- **KPI Card:** Place the metric label top-left, a semantic pastel icon chip top-right, the large `{typography.kpi-figure}` middle-left, and a concise high-contrast `{typography.caption}` descriptor underneath.
- **Status Badge:** Combine a 6px solid leading dot with short status copy inside a `{rounded.pill}` tint container so status never relies on color alone.
- **Operational Table:** Include at least four scannable columns (record code, entity/patient + department, status pill, and right-aligned tabular date/time or amount) with subtle row hover feedback.
- **Revenue & Trend Chart:** Render only real aggregated database series (such as `v_doanh_thu_ngay`) with labeled axes, hover tooltips, and a visible period selector; provide a concise numeric summary for accessibility.
- **Interactive Controls:** Transition explicit properties (`transform`, `background-color`, `border-color`) within 150–160ms using `cubic-bezier(0.23, 1, 0.32, 1)`. Apply `transform: scale(0.97)` on `:active` press, visible 2px focus outlines on `:focus-visible`, and honor `prefers-reduced-motion: reduce`.

## Do's and Don'ts

- **Do** bind every chart and KPI card to live backend queries or PostgreSQL reporting views.
- **Do** preserve keyboard focus indicators (`:focus-visible`) on every button, link, nav item, and table action.
- **Don't** render decorative placeholder bar charts alongside real financial figures.
- **Don't** use `transition: all`, `ease-in` curves on UI entrances, or `scale(0)` modal/popover animations.
- **Don't** set body captions or table headers in low-contrast gray below 4.5:1 against white or `{colors.canvas-ground}`.
