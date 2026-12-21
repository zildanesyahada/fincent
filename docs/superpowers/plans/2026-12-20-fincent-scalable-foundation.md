# Fincent Scalable Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Scaffold Fincent (MVP v1.0) with a pragmatic Feature-First scalable folder structure, core design tokens, utilities, SQLite configuration, and placeholder screens without implementing full feature logic.

**Architecture:** `fincent/lib/` is divided into `core/` (shared theme, constants, formatters, `sqflite` config, reusable widgets) and `features/` (`splash`, `home`, `wallets`, `transactions`, `analytics`, `ai_advisor`, `settings`). Every feature separates `data/` from `presentation/{providers,screens,widgets}` using `ChangeNotifier` stubs so UI files stay under 150 lines and never touch SQLite directly.

**Tech Stack:** Flutter (Dart `^3.9.2`), `sqflite ^2.4.2`, `path ^1.9.1`, `intl ^0.20.3`, `google_fonts ^8.1.0`, `flutter_lints ^5.0.0`.

**Spec:**
- `docs/product_requirements_document_fincent_mvp_v1_0.md`
- `docs/fincent_mvp_v1_0_design_system_specification.md`
- `.agents/skills/flutter-scalable-widget/SKILL.md`

## Global Constraints

- Every widget/screen file MUST be ≤ 150 lines (including imports).
- All UI copy MUST be in English (`en-US`); IDR formatting uses `id-ID` integer format (`Rp 18.750.000`, never `,00`).
- Use `Poppins` typeface and `FontFeature.tabularFigures()` for numeric values.
- `PRAGMA foreign_keys = ON;` enabled in `DatabaseHelper`.
- Placeholder scope only: no full CRUD, charts, calculator, or AI API logic yet.
- `flutter analyze` must exit with 0 issues.

## Review Focus

- `DatabaseHelper` enables foreign keys in `onConfigure`, not only `onCreate`, so existing DB connections also enforce referential integrity.
- `CurrencyFormatter.formatIdr` handles negative values (`-Rp 125.000`) and zero (`Rp 0`) cleanly without `,00` decimals.
- `CurrencyFormatter.formatCompactIdr` renders millions (`Rp 8.3M`) and thousands (`125K`) safely for small values (`< 1000`).
- `test/widget_test.dart` matches `FincentApp` instead of the deleted Flutter counter template `MyApp`.
- Every file under `screens/` and `widgets/` stays ≤ 150 lines and has zero `sqflite` imports.

---

### Task 1: Core Constants, Theme Tokens, and Formatters

**Files:**
- Create: `fincent/lib/core/constants/app_constants.dart`
- Create: `fincent/lib/core/theme/app_colors.dart`
- Create: `fincent/lib/core/theme/app_text_styles.dart`
- Create: `fincent/lib/core/theme/app_theme.dart`
- Create: `fincent/lib/core/utils/currency_formatter.dart`
- Create: `fincent/lib/core/utils/date_formatter.dart`

**Interfaces:**
- Produces:
  - `AppConstants` (`appName`, `databaseName`, `databaseVersion`, spacing/radius constants)
  - `AppColors` (Indigo Modern palette, semantic colors, `heroCardGradient`, `goalsBannerGradient`)
  - `AppTextStyles` (Poppins styles + `tabularFigures` list)
  - `AppTheme.lightTheme` (`ThemeData`)
  - `CurrencyFormatter.formatIdr(int amount, {bool showSign = false}) -> String`
  - `CurrencyFormatter.formatCompactIdr(int amount) -> String`
  - `DateFormatter.formatHeaderDate(DateTime date) -> String`
  - `DateFormatter.formatMonthYear(DateTime date) -> String`

- [ ] **Step 1:** Create `app_constants.dart`, `app_colors.dart`, `app_text_styles.dart`, and `app_theme.dart` using exact hex values and Poppins scale from the Design System Spec.
- [ ] **Step 2:** Create `currency_formatter.dart` and `date_formatter.dart` using `intl`.

### Task 2: Core Database Configuration & Reusable Widgets

**Files:**
- Create: `fincent/lib/core/database/database_helper.dart`
- Create: `fincent/lib/core/widgets/app_card.dart`
- Create: `fincent/lib/core/widgets/empty_state_view.dart`
- Create: `fincent/lib/core/widgets/main_bottom_nav.dart`

**Interfaces:**
- Consumes: `AppColors`, `AppConstants`
- Produces:
  - `DatabaseHelper.instance` (`sqflite` singleton with `PRAGMA foreign_keys = ON;`)
  - `AppCard` (`StatelessWidget`)
  - `EmptyStateView` (`StatelessWidget`)
  - `MainBottomNav` (`StatelessWidget` — 4-tab bar + center `+` FAB placeholder)

- [ ] **Step 1:** Implement `database_helper.dart` with lazy singleton DB initialization and `onConfigure` enabling `PRAGMA foreign_keys = ON;`.
- [ ] **Step 2:** Implement `app_card.dart`, `empty_state_view.dart`, and `main_bottom_nav.dart` (each ≤ 150 lines, `const` constructors, English copy).

### Task 3: Feature-First Module Placeholders & App Entry

**Files:**
- Create: `fincent/lib/features/splash/presentation/screens/splash_screen.dart`
- Create: `fincent/lib/features/home/{data/home_repository.dart,presentation/providers/home_provider.dart,presentation/screens/home_screen.dart,presentation/widgets/.gitkeep}`
- Create: `fincent/lib/features/wallets/{data/wallet_repository.dart,presentation/providers/wallet_provider.dart,presentation/screens/wallets_screen.dart,presentation/widgets/.gitkeep}`
- Create: `fincent/lib/features/transactions/{data/transaction_repository.dart,presentation/providers/transaction_provider.dart,presentation/screens/transactions_screen.dart,presentation/widgets/.gitkeep}`
- Create: `fincent/lib/features/analytics/{data/analytics_repository.dart,presentation/providers/analytics_provider.dart,presentation/screens/analytics_screen.dart,presentation/widgets/.gitkeep}`
- Create: `fincent/lib/features/ai_advisor/{data/ai_advisor_repository.dart,presentation/providers/ai_advisor_provider.dart,presentation/screens/ai_advisor_screen.dart,presentation/widgets/.gitkeep}`
- Create: `fincent/lib/features/settings/{data/settings_repository.dart,presentation/providers/settings_provider.dart,presentation/screens/settings_screen.dart,presentation/widgets/.gitkeep}`
- Create: `fincent/lib/app.dart`
- Modify: `fincent/lib/main.dart`
- Modify: `fincent/test/widget_test.dart`

**Interfaces:**
- Consumes: `AppTheme`, `AppConstants`, `EmptyStateView`, `MainBottomNav`
- Produces: `FincentApp` (`StatelessWidget`) rendering the 4-tab placeholder shell (`Home`, `Transactions`, `Analytics`, `AI Advisor`) with a center `+` action placeholder and English labels.

- [ ] **Step 1:** Create repository, `ChangeNotifier` provider, screen placeholder, and `widgets/.gitkeep` for each MVP feature module.
- [ ] **Step 2:** Create `app.dart`, update `main.dart` to launch `FincentApp`, and update `test/widget_test.dart` to verify `FincentApp` renders.

### Task 4: Verification (verification-before-completion)

- [ ] **Step 1:** Run formatter unit tests (`test/core/utils/currency_formatter_test.dart`) and widget smoke test (`test/widget_test.dart`) via `flutter test`.
- [ ] **Step 2:** Run PowerShell line-count check across all files in `fincent/lib/**/widgets` and `fincent/lib/**/screens` (every file ≤ 150 lines) and confirm zero `sqflite` imports in presentation UI files.
- [ ] **Step 3:** Run `flutter analyze` inside `fincent/` and confirm 0 errors/warnings/infos.
