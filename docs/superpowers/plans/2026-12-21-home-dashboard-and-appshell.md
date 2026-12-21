# Home Dashboard & AppShell Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task sequentially (no parallel subagents). Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the Fincent Home Dashboard matching FigCraft frame `702` (`02.1 - Home Dashboard`), connected to local SQLite (`sqflite`) so Total Balance dynamically sums non-goal wallets (including the wallet created during onboarding) with clean empty states, and verify `AppShell` navigation wiring.

**Architecture:** Extends the existing `lib/features/home/` feature module (avoiding duplicate folders with `app.dart`) and adds the initial SQLite schema inside `DatabaseHelper.onCreate`. `HomeRepository` handles SQLite queries; `HomeProvider` (`ChangeNotifier`) exposes masked balance state, Total Balance, wallets, active goals preview, monthly income/expense, and recent transactions. All UI components live as focused `StatelessWidget` files (≤ 150 lines each) with English copy, Poppins font, and `tabularFigures()`.

**Tech Stack:** Flutter (Dart `^3.9.2`), `sqflite ^2.4.2`, `google_fonts ^8.1.0`, `intl ^0.20.3`.

**Spec:**
- FigCraft `fincent.figcraft` — Frame `702` (`02.1 - Home Dashboard`)
- `docs/product_requirements_document_fincent_mvp_v1_0.md`
- `docs/fincent_mvp_v1_0_design_system_specification.md`
- `.agents/skills/flutter-scalable-widget/SKILL.md`

## Global Constraints

- Exact FigCraft frame `702` elements only: Top Bar (`Good Morning` / `Fincent` + AI & Settings icons), Hero Balance Card (`Total Balance`, eye toggle, `Income`, `Expense`), `My Wallets` horizontal strip + `See All`, `Savings Goals` card preview + `See All`, `Recent Transactions` grouped card + `See All`. No extra demo KPI cards or "100% offline" banners.
- All UI copy in **English**; font **Poppins**; IDR integer format (`Rp 1.500.000`, never `,00`) with `FontFeature.tabularFigures()`.
- **Total Balance** sums `wallets` where `is_goal = 0` (explicitly excludes Goal Wallets).
- Every widget/screen file MUST be **≤ 150 lines**.
- Zero `sqflite` imports inside `screens/` or `widgets/`.
- Sequential execution only; no background `flutter analyze`.

## Exact Design Mapping (Frame `702`)

- **Canvas:** `#F8FAFC` (`AppColors.background`), horizontal padding `16`
- **Top Bar (`h=52`):** Time-aware greeting (`Good Morning` / `Good Afternoon` / `Good Evening`, `#64748B`, `12`–`13`px) + bold `Fincent` (`#0F172A`, `20`–`22`px); right icons: Sparkle AI (`#4F46E5`) & Settings gear (`#0F172A`).
- **Hero Balance Card (`radius: 24`, `padding: 16h/20`):** Linear gradient `#0F172A` (0%) → `#1E1B4B` (55%) → `#3730A3` (100%); `Total Balance` label + eye mask toggle; balance `Rp 18.450.000` (masked `Rp ••••••••`); bottom row separated by `1px` vertical divider: `Income` (`↓ +Rp ...`, `#10B981`) and `Expense` (`↑ -Rp ...`, `#F43F5E`).
- **My Wallets Section:** Header `My Wallets` + `See All` (`#4F46E5`); horizontal scrollable white bordered cards (`width ~152`, `radius: 16`) showing tinted icon container, plain-text wallet type (`Bank`, `E-Wallet`, `Cash`), wallet name, and balance.
- **Savings Goals Section:** Header `Savings Goals` + `See All` (`#4F46E5`); white bordered preview card with title, `%` (`#4F46E5`), thin linear progress bar (`#4F46E5` on `#E2E8F0`), and `Rp current / Rp target` caption (or clean empty state when no goals exist).
- **Recent Transactions Section:** Header `Recent Transactions` + `See All` (`#4F46E5`); grouped white bordered card with hairline dividers, tinted icon box, title, `Category • Wallet • HH:mm`, and signed amount (`-Rp` rose / `+Rp` emerald) — or clean empty state when no transactions exist.
- **AppShell Bottom Nav (already aligned to frame `702`):** `MainBottomNav` (`Home` | `Transactions` | `[+]` | `Analytics` | `Wallets`) with notched white background and centered `#4F46E5` Quick Add FAB.

---

### Task 1: SQLite Schema & First Wallet Onboarding Persistence

**Files:**
- Modify: `fincent/lib/core/database/database_helper.dart` (create `wallets`, `categories`, `transactions`, `goals` tables with `INTEGER` IDR columns, `is_goal INTEGER NOT NULL DEFAULT 0` on `wallets`, and seed default categories in `onCreate`)
- Create: `fincent/lib/features/wallets/data/wallet_model.dart`
- Modify: `fincent/lib/features/wallets/data/wallet_repository.dart` (add `insertWallet(...)` and `getActiveWallets()` excluding goal wallets for Total Balance)
- Modify: `fincent/lib/features/onboarding/presentation/screens/first_wallet_setup_screen.dart` (persist the wallet on `Start Tracking` when not skipped, using `parsedInitialBalance`)

### Task 2: Home Data Models, Repository & Provider

**Files:**
- Create: `fincent/lib/features/home/data/dashboard_snapshot.dart` (lightweight data classes: `DashboardSnapshot`, `GoalPreview`, `RecentTransactionItem`)
- Modify: `fincent/lib/features/home/data/home_repository.dart` (query non-goal wallets for `totalBalance`, current-month `income`/`expense` excluding transfers, top active goal, and latest 5 transactions)
- Modify: `fincent/lib/features/home/presentation/providers/home_provider.dart` (`ChangeNotifier` with `loadDashboard()`, `toggleBalanceMask()`, `isLoading`, and `snapshot`)

### Task 3: Home Dashboard UI Widgets (each ≤ 150 lines)

**Files:**
- Create: `fincent/lib/features/home/presentation/widgets/dashboard_header.dart`
- Create: `fincent/lib/features/home/presentation/widgets/hero_balance_card.dart`
- Create: `fincent/lib/features/home/presentation/widgets/dashboard_section_header.dart`
- Create: `fincent/lib/features/home/presentation/widgets/wallets_preview_strip.dart`
- Create: `fincent/lib/features/home/presentation/widgets/goals_preview_card.dart`
- Create: `fincent/lib/features/home/presentation/widgets/recent_transactions_card.dart`
- Modify: `fincent/lib/features/home/presentation/screens/home_screen.dart` (connects `HomeProvider`, `RefreshIndicator`, and wires `See All`, AI Advisor, Settings callbacks)

### Task 4: AppShell Callback Wiring & Verification

**Files:**
- Modify: `fincent/lib/app.dart` (wire `HomeScreen`'s `See All` callbacks cleanly to tab switching: `My Wallets → tab 3`, `Savings Goals → tab 2`, `Recent Transactions → tab 1`, plus `AI Advisor` & `Settings` routes)
- Verify: `Get-ChildItem` line-count check (all widget/screen files ≤ 150 lines), zero `sqflite` imports in `screens/` or `widgets/`, manual syntax & import review (no background `flutter analyze`).
