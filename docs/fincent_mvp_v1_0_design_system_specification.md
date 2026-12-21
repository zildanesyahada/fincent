---
name: "Fincent Design System (MVP v1.0)"
description: "Offline-First IDR Mobile Money Tracker Design System for Flutter (Android & iOS-ready)"
version: "1.0.0"
language: "en-US (UI Copy) / id-ID (IDR Currency Format)"
platform: "Flutter (Dart) + SQLite (sqflite)"
default_theme: "Indigo Modern"
tokens:
  colors:
    primary: "#4F46E5"
    primary-hover: "#4338CA"
    primary-soft: "#EEF0FF"
    primary-content: "#FFFFFF"
    deep-slate: "#1E293B"
    background: "#F8FAFC"
    surface: "#FFFFFF"
    surface-subtle: "#F1F5F9"
    text-primary: "#0F172A"
    text-secondary: "#64748B"
    text-tertiary: "#94A3B8"
    border: "#E2E8F0"
    border-subtle: "#F1F5F9"
    success: "#10B981"
    success-text: "#059669"
    success-soft: "#ECFDF5"
    warning: "#F59E0B"
    warning-text: "#D97706"
    warning-soft: "#FFFBEB"
    error: "#EF4444"
    error-text: "#E11D48"
    error-soft: "#FEF2F2"
    info: "#3B82F6"
    info-soft: "#EFF6FF"
    gradients:
      hero-card: "linear-gradient(135deg, #1E293B 0%, #2D3654 55%, #4F46E5 100%)"
      goals-banner: "linear-gradient(135deg, #1E293B 0%, #262E48 65%, #3D4585 100%)"
  typography:
    font-sans: "'Poppins', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif"
    numeric-variant: "tabular-nums"
    scale:
      hero-balance: { size: "28px", lineHeight: "1.15", weight: "800", letterSpacing: "-0.03em" }
      screen-title: { size: "20px", lineHeight: "1.25", weight: "800", letterSpacing: "-0.02em" }
      kpi-value: { size: "18px", lineHeight: "1.25", weight: "800", letterSpacing: "-0.02em" }
      section-title: { size: "14px", lineHeight: "1.35", weight: "700", letterSpacing: "-0.01em" }
      card-title: { size: "13px", lineHeight: "1.35", weight: "700", letterSpacing: "0" }
      body-sm: { size: "12px", lineHeight: "1.5", weight: "500", letterSpacing: "0" }
      caption: { size: "11px", lineHeight: "1.45", weight: "500", letterSpacing: "0.01em" }
      micro-label: { size: "10px", lineHeight: "1.4", weight: "600", letterSpacing: "0.02em" }
  spacing:
    base: "4px"
    xs: "4px"
    sm: "8px"
    md: "12px"
    lg: "16px"
    xl: "20px"
    2xl: "24px"
    3xl: "32px"
    screen-horizontal: "16px"
    section-gap: "20px"
    card-gap: "12px"
  radius:
    xs: "4px"
    sm: "8px"
    md: "12px"
    lg: "16px"
    xl: "20px"
    2xl: "24px"
    sheet-top: "28px"
    full: "9999px"
  elevation:
    card: "0 1px 2px 0 rgba(15, 23, 42, 0.04)"
    hero: "0 10px 25px -5px rgba(30, 41, 59, 0.22)"
    fab: "0 8px 20px -4px rgba(79, 70, 229, 0.35)"
    border-hairline: "1px solid #E2E8F0"
---

# Fincent (MVP v1.0) — Design System & UI/UX Specification

## 1. Visual Philosophy & Anti-Clutter Principles

Fincent is designed as a **Crisp Modern Fintech** mobile application that matches the daily tracking utility of Money+ (built-in calculator, calendar view, multi-wallet) while eliminating visual density and clutter.

1. **Zero-Pill Read-Only Labels:** Never wrap read-only metadata, status words (`Safe`, `Warning`, `Over Budget`), wallet types (`Bank`, `Digital Bank`, `E-Wallet`, `Cash`), KPI deltas (`↑ +6% vs Nov (36%)`), percentages (`42%`, `81% Used`), or active chart month labels in decorative pills or mini-cards. Use clean, color-coded plain typography instead.
2. **Progressive Disclosure:** Surface only the highest-signal figures on primary screens. Secondary actions (Edit/Delete Goal, Edit/Delete Budget, Transaction Details, Category Management) live inside modal bottom sheets.
3. **80/20 Neutral-to-Semantic Ratio:** 80–85% of every screen uses soft neutral canvas (`#F8FAFC`) and crisp white cards (`#FFFFFF`) separated by `1px` hairline borders (`#E2E8F0`). Saturated colors are strictly reserved for primary actions (`#4F46E5`) and financial semantics (Emerald for Income/Safe, Rose for Expense/Over Budget, Amber for Warning, Blue for Transfer).
4. **Thumb-Friendly Ergonomics:** All high-frequency interactions—Bottom Navigation, Center `+` FAB, Quick Add 4×4 Calculator Keypad, and Save buttons—sit in the lower half of the viewport with minimum `44×44dp` tap targets.

---

## 2. Color System & Contrast Standards (WCAG AA)

| Token | Hex | Role | Contrast Notes |
| :--- | :--- | :--- | :--- |
| `primary` | `#4F46E5` | Center FAB, active tab, active segmented pill, primary CTAs, savings ring | `#FFFFFF` on `#4F46E5` = **6.29:1** (WCAG AA+) |
| `deep-slate` | `#1E293B` | Hero Balance Card base, Goals Banner base | `#FFFFFF` on `#1E293B` = **14.7:1** (WCAG AAA) |
| `background` | `#F8FAFC` | Soft neutral screen canvas (avoids harsh `#FFFFFF` glare) | Base canvas |
| `surface` | `#FFFFFF` | Elevated cards, bottom sheets, bottom navigation bar | Paired with `1px solid #E2E8F0` |
| `text-primary` | `#0F172A` | Titles, amounts, primary labels (avoids pure `#000000`) | On `#FFFFFF` = **17.4:1** (WCAG AAA) |
| `text-secondary` | `#64748B` | Subtitles, timestamps, wallet types, axis labels | On `#FFFFFF` = **4.76:1** (WCAG AA) |
| `success-text` | `#059669` | Income values, positive net savings, `Safe` status | On `#FFFFFF` = **3.77:1** (Large/Bold) / `#047857` for small text |
| `warning-text` | `#D97706` | `Warning` budget status (`75%–95%`), offline banner | Paired with `#FFFBEB` surface when needed |
| `error-text` | `#E11D48` | Expense emphasis, `Over Budget` (`>95%`), delete actions | On `#FFFFFF` = **4.70:1** (WCAG AA) |

### Optional Secondary Theme Presets (Design-Ready)
- **Emerald Trust:** Primary `#059669`, Soft `#E6F9F0`, Canvas `#F4F7F6`, Hero `#064E3B → #10B981`.
- **Violet Modern:** Primary `#7C3AED`, Soft `#F3EEFF`, Canvas `#F6F5FC`, Hero `#3B0764 → #7C3AED`.

---

## 3. Typography & IDR Numeric Formatting Rules

- **Typeface:** `Poppins` (Weights `400`, `500`, `600`, `700`).
- **Mandatory Tabular Figures:** Every monetary value, percentage, date, and chart axis **must** enable tabular figures (`fontFeatures: [FontFeature.tabularFigures()]` in Flutter) so rupiah digits align vertically without jitter.
- **IDR Display Standards:**
  - **Storage:** Always stored as `INTEGER` in SQLite (no floating-point decimals).
  - **Full Format:** `Rp 18.750.000` (dot thousand separator, **never** append `,00`).
  - **Compact Format (Charts & Tight Cells):** `Rp 8.3M` (millions), `125K` (thousands).
  - **Signed Prefixes:** Income `+Rp 7.000.000`, Expense `-Rp 125.000`, Transfer `Rp 500.000` (neutral/blue).

---

## 4. Layout, Spacing Rhythm & Nested Radius Formula

- **Grid:** 4-column mobile layout (`16px` horizontal screen padding, `12px` card gutters, `20px` vertical section spacing).
- **Spacing Scale:** Strict `4px` / `8px` multiples (`4, 8, 12, 16, 20, 24, 32px`).
- **Vertical Proximity:** Space above a section heading (`20px`) is always $\ge 2\times$ the space below it (`8px–10px`) to bind headings to their content.
- **Nested Corner Radius Formula:** $R_{\text{inner}} = \max(0, R_{\text{outer}} - \text{Padding})$.
  - Hero Card (`24px` radius, `20px` padding) → inner circular icons (`9999px`).
  - Standard Card (`20px` radius, `16px` padding) → inner icon containers (`12px`), inner buttons (`12px–14px`).
  - Modal Bottom Sheet (`28px` top radius, `20px` padding) → inner inputs & calculator keys (`12px–14px`).

---

## 5. Navigation Architecture & Screen Specifications

### Bottom Navigation Bar (Fixed)
4 equal tabs + 1 elevated center circular FAB (`56×56dp`, `-28dp` top offset, `4px` white ring, colored glow shadow):
`Home` | `Transactions` | **`[ + ]`** | `Analytics` | `AI Advisor`

### Screen 1: Home (Dashboard)
- **Top Bar:** Subtle greeting (`Welcome back`), bold app title (`Fincent`), and circular Settings icon button on the right.
- **Hero Balance Card:** Dark Slate-to-Indigo gradient (`24px` radius). Shows `Total Balance`, Eye toggle (masks balances as `Rp ••••••••`), and a bottom row displaying **Income** and **Expense** directly on the card surface separated solely by a `1px` vertical divider `|` (no inner box/card).
- **My Wallets:** Horizontal scroll strip of wallet cards (`146px` min width) with tinted category icon, plain-text wallet type (`Bank`, `Digital Bank`, `E-Wallet`, `Cash`), wallet name, and balance. Header includes a `Transfer` quick action button.
- **Savings Goals Preview:** Up to 2 active goals with thin progress bar and plain percentage text, tapping through to `Analytics → Goals`.
- **Recent Transactions:** Single grouped white card with `1px` hairline dividers showing the 5 latest transactions.

### Screen 2: Transactions (List & Calendar View)
- **Header:** Title + period label (`Dec 2026`).
- **View Switcher:** Full-width 2-segment control (`List` | `Calendar`).
- **Search & Filters:** Search input + horizontally scrollable filter chips (`All`, `Expense`, `Income`, `Transfer` + Wallet chips).
- **List Mode:** Grouped by date with daily header (`Today · Dec 18, 2026`) and net daily total. Tapping any row opens a Transaction Detail Bottom Sheet with Delete capability (automatically recalculating wallet balances).
- **Calendar Mode:** Clean 7-column month grid showing date + colored activity dots (Emerald for income, Rose for expense). Selected day highlights in Primary; below the grid, that day's transactions render as tinted event-style cards with a `4px` left accent border.

### Screen 3: Quick Add (`+`) + Built-in Calculator
- Opens as a tall Modal Bottom Sheet (`28px` top radius).
- **Type Switcher:** 3-segment control (`Expense` | `Income` | `Transfer`) with semantic active tint.
- **Amount Display:** Shows live arithmetic expression on top (`25000+12000`) and formatted IDR result below (`Rp 37.000`).
- **Fast Pickers:** Horizontal wallet chips (or `From → To` selectors for Transfer), horizontal category chips, date badge, and optional note input.
- **Custom 4×4 Calculator Keypad:** Includes `C`, `÷`, `×`, `DEL`, digits `0–9`, `00`, `000`, `−`, `+`, and a tall primary action key that dynamically switches between **`=`** (when an operator is active) and **`Save`** (when ready to commit).

### Screen 4: Analytics (Overview, Budget, Goals)
- **Top 3-Segment Control:** `Overview` | `Budget` | `Goals`. Right header action adapts per tab (Period dropdown on Overview, `+ Budget` on Budget, `+ Goal` on Goals).
- **Overview Tab:**
  1. **Monthly Savings Rate Card:** Circular progress ring showing $\text{Savings Rate} = \frac{\text{Income} - \text{Expense}}{\text{Income}} \times 100\%$, paired with `Net Saved This Month` (`+Rp 3.450.000`), transparent source line (`42% of Rp 8.300.000 income`), and plain-text delta (`↑ +6% vs Nov (36%)`).
  2. **6-Month Cash Flow Card:** Toggleable between **`In vs Out`** (default Grouped Bar Chart comparing Income vs Expense with Y-axis `0 / 5M / 10M`) and **`Net Trend`** (smooth Area/Line Chart plotting Monthly Net Savings with Y-axis `0 / 2.5M / 5M`). Includes a plain-text interactive readout strip above the chart and plain-text month labels below.
  3. **Spending by Category Card:** Donut chart with total spent inside the ring + right-aligned breakdown legend (`Category`, compact IDR, `%`).
- **Budget Tab:**
  - Monthly Budget summary strip (`Monthly Budget Total` + plain-text `% Used`).
  - Category budget cards with semantic color-coded progress bars (`<75%` Safe Green, `75–95%` Warning Amber, `>95%` Over Budget Rose), plain-text status labels, and `⋮` action sheet for **Edit** and **Delete**.
  - Dashed `+ Add Category Budget` button at the bottom.
- **Goals Tab:**
  - Dark Slate Navy banner (`Build Your Future` + total saved summary).
  - Goal cards with icon, progress bar, target date, **`+ Save`** deposit button (opens wallet-to-goal deposit sheet), and `⋮` action sheet for **Edit** and **Smart Delete** (if saved balance $> 0$, prompts user to either **Refund to Wallet** or **Delete without refunding**).
  - Dashed `+ Create New Goal` button at the bottom.

### Screen 5: AI Advisor (Chat Room)
- **Header:** Sparkle avatar, `Fincent AI` title, live status dot (`Online` / `Offline`), and `Reset Chat` icon button.
- **Context Strip:** Subtle border-bottom bar (`Analyzing Dec 2026 local summary`) with database icon—plain text, no pill.
- **Chat Thread:** User bubbles right-aligned in Primary `#4F46E5`; AI responses left-aligned in white surface cards with `1px` border.
- **Composer & Offline Handling:** Horizontal quick prompt chips above a pill input field. When offline, prompt chips are replaced by a soft amber offline banner (*"Offline mode — chat history remains readable. Connect to send new messages."*), history stays scrollable, and input/send controls are disabled gracefully.

### Screen 6: Settings
- **Data & Customization Card:** `Manage Custom Categories` (opens bottom sheet to add/delete categories) and `Export CSV` (generates and downloads `.csv` transaction history).
- **Danger Zone Card:** `Reset All Data` with rose accent and a mandatory confirmation modal dialog before wiping local SQLite data.

---

## 6. Flutter Implementation Mapping

- **ThemeData:** Define `ColorScheme.fromSeed(seedColor: const Color(0xFF4F46E5))` with `scaffoldBackgroundColor: const Color(0xFFF8FAFC)` and `useMaterial3: true`.
- **Typography:** Use `google_fonts` (`GoogleFonts.poppinsTextTheme()`) and apply `TextStyle(fontFeatures: [FontFeature.tabularFigures()])` on all currency/metric `Text` widgets.
- **Charts:** Use `fl_chart` (`PieChart` for Donut, `BarChart` for 6-Month `In vs Out`, `LineChart` with `isCurved: true` and `belowBarData` gradient for `Net Trend`).
- **Modals & Sheets:** Use `showModalBottomSheet(isScrollControlled: true, shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))))`.
- **Icons:** Use `lucide_icons` (stroke width `1.75–2.0`) to maintain 1:1 visual parity with the prototype.