# Bệnh Viện Hồng Ngọc Ver2 — UI/UX Audit, Benchmark & Interaction Polish Plan

Written against: commit `4a79cf0` (`D:\Hồng ngọc Ver2`, branch `main`) + reference capture `taste/hong-ngoc-ver2/source.jpg` (1024×576).

---

## Part A — Improve-UI Audit (Strict Evidence Gate)

### Design language
- **Audited surface:** Reference dashboard overview (`taste/hong-ngoc-ver2/source.jpg`) adopted as the visual baseline for **Bệnh Viện Hồng Ngọc Ver2** (`D:\Hồng ngọc Ver2`).
- **Design sources:** [DESIGN.md](../DESIGN.md), [taste/hong-ngoc-ver2/index.html](../taste/hong-ngoc-ver2/index.html), and `database/migrations/V8__views_bao_cao.sql`.
- **Documented decisions:** Dark navy sidebar (`#152849`), cool off-white canvas (`#f6f5fa`), white cards (`#ffffff`) with 1px `#e6e8f0` hairlines, cobalt primary CTA (`#3166db`), `Be Vietnam Pro` + `JetBrains Mono` typography, WCAG AA ≥ 4.5:1 ink contrast, real data charts only.
- **Governing owners and consumers:** `DESIGN.md` (tokens & contracts), `taste/hong-ngoc-ver2/index.html` (live CSS/HTML primitives), future Spring Boot static/frontend shell under `D:\Hồng ngọc Ver2\app\src\main\resources\static\` (not yet created).
- **Explicit exceptions:** None documented.

### Findings

| # | Problem | Evidence | Proposed change | Scope | Confidence |
| --- | --- | --- | --- | --- | --- |
| 1 | **Fake decorative bar chart next to real revenue figure** | Rendered reference (`source.jpg`, bottom-right card) displays a 12-bar gradient graphic directly below `2.014.685.000 đ` with footnote *"Biểu đồ minh họa giao diện, không đại diện cho chuỗi doanh thu"*. Directly contradicts `DESIGN.md` (*Revenue & Trend Chart* + *Don'ts*) and `ui-ux-pro-max` Chart integrity rules. | Replace decorative bars with a real time-series bar/area chart bound to `v_doanh_thu_ngay` / `hoa_don` (`V8__views_bao_cao.sql`), with X-axis dates, Y-axis units, hover tooltip, 7N/30N toggle, and accessible numeric summary. | Overview Revenue Card & Reports view | **High** |
| 2 | **Sub-labels, eyebrows, and table headers fail WCAG AA contrast (4.5:1)** | Measured pixel picks from `source.jpg` (`crop-kpis.png`, `crop-bottom.png`, `crop-header.png`) show captions (`Khách hàng đang hoạt động`, `Cập nhật từ dữ liệu hệ thống`) and table headers (`MÃ PHIẾU`, `TRẠNG THÁI`) rendered around `#939db0` on `#ffffff` (~2.7:1 ratio), failing `DESIGN.md` (`ink-muted`) and `ui-ux-pro-max` Priority #1/#6. | Apply `{colors.ink-muted}` (`#5c6882`, ≥5.4:1 on `#ffffff`, ≥5.0:1 on `#f6f5fa`) to all captions, eyebrows, and table headers; enforce minimum 13px for readable body captions. | All KPI cards, section subtitles, breadcrumbs, and table headers | **High** |
| 3 | **Sparse 3-column table wastes horizontal width and hides clinical context** | Rendered reference (`source.jpg`, bottom-left panel ~62% of content width) renders only `MÃ PHIẾU`, `TRẠNG THÁI`, and `NGÀY TIẾP NHẬN` with wide empty gutters between columns, forcing extra clicks to identify the patient, doctor, or department. | Expand the overview table to 4–5 scannable columns (`Mã ca/đơn`, `Bệnh nhân & Khoa`, `Bác sĩ`, `Trạng thái`, `Thời gian` right-aligned `tabular-nums`) inside an `overflow-x-auto` wrapper. | Overview Recent Activity Table & List views | **High** |

### Improve first
**Finding #1 (Fake decorative bar chart on the Revenue Card)** — Highest leverage because displaying fabricated bar heights beside a real VND revenue total actively misleads hospital administrators and immediately undermines trust during live demos or defense presentations. Wiring it to `v_doanh_thu_ngay` fixes data truthfulness and showcases the PostgreSQL reporting views built in `V8__views_bao_cao.sql`.

---

## Self-Contained Implementation Plan (Finding #1 + #2 + #3)

### Evidence chain
- **Surface:** Future Hồng Ngọc Ver2 Overview Dashboard (`app/src/main/resources/static/index.html` + modular CSS/JS or React frontend).
- **Problem:** Reference screenshot contains a non-data placeholder revenue chart, sub-4.5:1 muted text contrast, and an under-populated 3-column recent activity table.
- **Design evidence:** `DESIGN.md` (`colors.ink-muted`, `typography.caption`, `Components -> Revenue & Trend Chart`, `Components -> Operational Table`) and `taste/hong-ngoc-ver2/index.html` (`#signature`, `#kpi-cards`, `#status-badges`).
- **Owner:** Frontend shell (to be created under `app/src/main/resources/static/` or dedicated frontend directory) + Spring Boot reporting endpoint backed by `V8__views_bao_cao.sql`.
- **Scope and affected surfaces:** Overview dashboard, KPI strip, Recent Encounters/Prescriptions table, Revenue card, and shared CSS token stylesheet.
- **Uncertainty:** Backend currently exposes `AuthController`, `DonThuocController`, and `HealthController`; a `BaoCaoController` / `DashboardController` endpoint querying `v_doanh_thu_ngay` and recent `ca_kham` will be needed when wiring live data.

### Design decision
Implement the Hồng Ngọc Ver2 dashboard shell directly from `DESIGN.md` tokens and `taste/hong-ngoc-ver2/index.html` primitives while correcting all three audited defects at build time so no placeholder charts, low-contrast captions, or sparse tables enter the codebase.

### Reuse
- Tokens: `DESIGN.md` YAML frontmatter (`--color-*`, `--text-*`, `--radius-*`, `--spacing-*`) and `:root` block from `taste/hong-ngoc-ver2/index.html`.
- Primitives: `#sidebar-nav`, `#buttons`, `#kpi-cards`, `#status-badges`, `#application` in `taste/hong-ngoc-ver2/index.html`.
- Exemplar: `taste/hong-ngoc-ver2/index.html` (`#signature` for overall layout + real 7-day SVG revenue bar chart).

### Changes
1. **Shared Design Tokens & Base Stylesheet** (`tokens.css` / `app.css`)
   - Change: Import `Be Vietnam Pro` (400/500/600/700) + `JetBrains Mono` (500/600); map every token from `DESIGN.md`; enforce `--color-ink-muted: #5c6882` and `font-variant-numeric: tabular-nums` on KPI/table numeric classes.
   - Preserve: Dark navy sidebar `#152849`, cool light canvas `#f6f5fa`, white cards `#ffffff`, cobalt CTA `#3166db`, pastel semantic icon chips.
   - Verify: Contrast ratio ≥ 4.5:1 on every text/background pair; zero raw hex drift.
2. **Revenue Card with Live Time-Series Chart**
   - Change: Render a real 7-day / 30-day bar chart fed by `v_doanh_thu_ngay` (grouped by day from `hoa_don`), displaying day labels (`T2–CN` or `dd/MM`), unit caption (`triệu VNĐ`), interactive hover tooltip with exact VND value, and period delta badge. Remove any disclaimer about placeholder graphics.
   - Preserve: Card header layout, emerald `₫` icon chip (`#eaf8ef` / `#158058`), bold tabular VND headline.
   - Verify: Bar heights scale proportionally to actual database totals; keyboard focus or hover reveals exact daily amounts; empty-state message renders cleanly if 0 rows.
3. **Recent Encounters / Prescriptions Table**
   - Change: Render 4–5 columns (`Mã ca/đơn` in `JetBrains Mono`, `Bệnh nhân & Khoa`, `Bác sĩ`, `Trạng thái` pill with 6px dot, right-aligned `Thời gian`) inside an `overflow-x-auto` container with 12px vertical row padding and `#f6f5fa` fine-pointer row hover.
   - Preserve: Card header + `Xem tất cả →` cobalt link + pill status styling.
   - Verify: Zero awkward empty horizontal voids at 1366px/1440px and zero page-level horizontal overflow at 768px/390px.

### Scope
- **Inherit:** All Hồng Ngọc Ver2 dashboard views (Tổng quan, Ca khám, Đơn thuốc, Kho thuốc FEFO, Hóa đơn).
- **Verify:** Desktop (`1440×900`, `1366×768`), Tablet (`768×1024`), Mobile (`390×844`).
- **Exclude:** Existing Java entities/Flyway migrations (`V1`–`V8`), which remain untouched by this UI plan.

### Validation
- **Product:** Admin/doctor can read live 7-day revenue trend, identify low-stock FEFO lots, and scan patient + department + status in one glance without clicking into each row.
- **Interface:** Test with empty state (0 rows), large VND figures (`>10 tỷ`), long Vietnamese patient/drug names, keyboard Tab navigation, and `prefers-reduced-motion: reduce`.
- **System:** Confirm 100% reuse of `DESIGN.md` tokens and no duplicate parallel color scales.
- **Repository:** `node "C:\Users\admin\.agents\skills\extract-taste\measure.mjs" check "D:\Hồng ngọc Ver2\taste\hong-ngoc-ver2\index.html"` → `No problems.`

### Stop conditions
- Stop if the backend reporting endpoint schema diverges from `V8__views_bao_cao.sql`, or if the user chooses a separate React/Vite SPA instead of Spring Boot `static/` templates.

### Design documentation
- After acceptance and validation: No `DESIGN.md` changes required (these three rules are already codified in `DESIGN.md`).

---

## Part B — UI/UX Pro Max Dashboard Benchmark

| Priority | Category | Reference Screenshot Status | Hồng Ngọc Ver2 Target Standard |
| --- | --- | --- | --- |
| 1 (CRITICAL) | **Accessibility & Contrast** | Muted captions/headers ~2.7:1 (FAIL); no visible focus ring evidence | Enforce `#5c6882` (≥5.0:1 AA) + `2px solid #3166db` `outline-offset: 2px` on `:focus-visible`; atomic `role="status"` on live system indicator |
| 2 (CRITICAL) | **Touch & Interaction** | Static capture; needs explicit press/hover/loading feedback | Min 40–44px interactive height, `>=8px` spacing between controls, loading skeleton/disabled states on async submits |
| 4 (HIGH) | **Style & App Shell** | Strong dark-navy + light-canvas App Shell (matches Density 8/10) | Keep App Shell (256px sidebar + 64px topbar + 4-KPI strip + asymmetric grid); use crisp SVG icons only (no emoji) |
| 5 (HIGH) | **Layout & Responsive** | Desktop-only capture; 3-column table has dead space | Collapsible mobile drawer rail `<1024px`, `overflow-x-auto` table wrapper, 4–5 balanced clinical columns |
| 6 (MEDIUM) | **Typography (Vietnamese)** | Clean geometric sans, small sub-labels | `Be Vietnam Pro` (native Vietnamese diacritics) + `JetBrains Mono` for IDs; `14px` body, `13px` caption floor, `tabular-nums` |
| 10 (LOW/DATA) | **Charts & Data** | Fake placeholder bar chart (CRITICAL data-trust failure) | Real `v_doanh_thu_ngay` bar/area chart with axis labels, hover tooltip, keyboard focus values, and summary text |

---

## Part C — Emil Kowalski (`emil-design-eng`) Interaction Polish Matrix

| Before | After | Why |
| --- | --- | --- |
| `transition: all 300ms ease` on buttons & cards | `transition: transform 160ms var(--ease-out), background-color 150ms ease` (`--ease-out: cubic-bezier(0.23, 1, 0.32, 1)`) | Explicit properties prevent accidental layout/paint animations; custom `ease-out` starts fast and feels responsive |
| No `:active` press feedback on primary CTA (`+ Tiếp nhận`) or nav buttons | `button:active { transform: scale(0.97); }` | Subtle 3% press compression confirms the interface heard the click immediately |
| Unscoped `:hover` styles on cards, table rows, and nav links | Wrap hover effects inside `@media (hover: hover) and (pointer: fine) { ... }` | Prevents sticky hover states after tapping on tablets/phones |
| Jumpy `translateY(-4px)` hover lift on KPI cards / high-frequency rows | Calm `border-color` + subtle shadow tint (`150ms ease`), zero Y-shift on scan surfaces | Staff scan KPI cards and table rows hundreds of times/day; movement on high-frequency surfaces creates fatigue |
| `transform: scale(0)` or instant pop for modals/dropdowns | Start from `transform: scale(0.95); opacity: 0` → `scale(1); opacity: 1` (`180–220ms var(--ease-out)`, exit faster at `150ms`); popovers use trigger `transform-origin`, modals stay centered | Nothing in the real world appears from zero size; origin-aware popovers maintain spatial continuity |
| Keyframe animations on rapidly toggled toasts/tabs | Interruptible CSS `transition` on `transform` & `opacity` | Transitions smoothly retarget mid-flight instead of restarting from frame 0 |
| Tooltip delay repeated on every adjacent toolbar icon | Initial hover delay (`350ms`), then `0ms` instant switch while moving across sibling tooltips | Feels noticeably faster without causing accidental tooltip flicker |
| No `prefers-reduced-motion` handling | `@media (prefers-reduced-motion: reduce)` disables transforms/slides while keeping subtle opacity/color state transitions | Prevents motion sickness while preserving clear state comprehension |
