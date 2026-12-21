# Quick Add & Transactions (List + Calendar) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task sequentially (no parallel subagents). Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement Quick Add modal bottom sheet (`Expense`, `Income`, `Transfer`) with atomic SQLite balance updates and the full Transactions screen (`List` & `Calendar` views) using a shared `TransactionListTile`, automatically keeping Home Dashboard and Transactions in sync.

**Architecture:** Extends `lib/features/transactions/` and adds a shared `TransactionListTile` in `lib/core/widgets/`. `TransactionRepository` wraps every insert/update/delete inside `db.transaction(...)` so wallet balances stay strictly accurate and transfers never count toward Income/Expense. `AppShell` owns both `HomeProvider` and `TransactionsProvider` instances and triggers a synchronized reload whenever a transaction changes.

**Tech Stack:** Flutter (Dart `^3.9.2`), `sqflite ^2.4.2`, `google_fonts ^8.1.0`, `intl ^0.20.3`, existing `ThousandsSeparatorInputFormatter`.

**Spec:**
- FigCraft `fincent.figcraft`: Frames `1342` (Expense), `2441` (Income), `2620` (Transfer), `1486` (Transactions List), `888` (Transactions Calendar)
- `.agents/skills/flutter-scalable-widget/SKILL.md`

## Global Constraints

- All UI copy in **English**; font **Poppins**; IDR integer format (`Rp 1.500.000`, never `,00`) with `FontFeature.tabularFigures()`.
- Permanent non-deletable **`Rp` prefix** using `idr_input_formatter.dart` + `FilteringTextInputFormatter.digitsOnly`.
- Atomic SQLite updates (`db.transaction`) for insert, update, and delete; `transfer` adjusts both wallets and is excluded from Income/Expense summaries.
- Shared `TransactionListTile` in `lib/core/widgets/` used by both Home and Transactions.
- Every widget/screen file MUST be **≤ 150 lines**; zero `sqflite` imports in `screens/` or `widgets/`.
- Sequential execution only; no background `flutter analyze`.

---

### Task 1: Shared `TransactionListTile` & Home Refactor

**Files:**
- Create: `fincent/lib/core/widgets/transaction_list_tile.dart`
- Modify: `fincent/lib/features/home/presentation/widgets/recent_transactions_card.dart` (reuse `TransactionListTile`)
- Delete/replace usage: `fincent/lib/features/home/presentation/widgets/recent_transaction_row.dart` (kept or replaced cleanly)

### Task 2: Transaction Data Models & Atomic Repository

**Files:**
- Create: `fincent/lib/features/transactions/data/transaction_model.dart` (`TransactionModel`, `CategoryModel`)
- Modify: `fincent/lib/features/transactions/data/transaction_repository.dart`
  - `getCategories({String? type})`
  - `getTransactions({required int year, required int month, String? type, int? walletId, int? categoryId, String? search})`
  - `insertTransaction(TransactionModel)` inside `db.transaction(...)`
  - `updateTransaction(TransactionModel oldTx, TransactionModel newTx)` inside `db.transaction(...)`
  - `deleteTransaction(TransactionModel tx)` inside `db.transaction(...)`

### Task 3: `TransactionsProvider` & Shared `AppShell` State Sync

**Files:**
- Modify: `fincent/lib/features/transactions/presentation/providers/transaction_provider.dart` (filters, month navigation, view mode List/Calendar, selected calendar day, CRUD wrappers calling optional `onDataChanged` callback)
- Modify: `fincent/lib/features/home/presentation/screens/home_screen.dart` (accept optional external `HomeProvider`)
- Modify: `fincent/lib/app.dart` (hold `HomeProvider` + `TransactionsProvider`, wire `onDataChanged` to reload both, and open `QuickAddSheet` from center `[+]` FAB)

### Task 4: Quick Add Bottom Sheet (Expense / Income / Transfer)

**Files:**
- Create: `fincent/lib/features/transactions/presentation/widgets/quick_add_type_switcher.dart` (3-segment `Expense` / `Income` / `Transfer`)
- Create: `fincent/lib/features/transactions/presentation/widgets/quick_add_pickers_row.dart` (inline modal pickers for Wallet, Category, or From ⇄ To Wallet without page jumping)
- Create: `fincent/lib/features/transactions/presentation/widgets/quick_add_sheet.dart` (modal bottom sheet with permanent `Rp` amount field using `ThousandsSeparatorInputFormatter`, note, date picker, and `Save` button; supports both create & edit mode)

### Task 5: Transactions Screen (List & Calendar View) + Detail/Delete Sheet

**Files:**
- Create: `fincent/lib/features/transactions/presentation/widgets/transactions_filter_bar.dart` (search box + `Dec 2026`, `Type`, `Wallet`, `Category` filter chips)
- Create: `fincent/lib/features/transactions/presentation/widgets/transactions_summary_card.dart` (`Income` | `Expense` | `Net` compact summary card)
- Create: `fincent/lib/features/transactions/presentation/widgets/transactions_list_view.dart` (grouped by date using `TransactionListTile` + clean empty state)
- Create: `fincent/lib/features/transactions/presentation/widgets/transactions_calendar_view.dart` (7-column `Mon–Sun` grid with compact daily net totals + selected day transactions list)
- Create: `fincent/lib/features/transactions/presentation/widgets/transaction_detail_sheet.dart` (view details, `Edit` reopens `QuickAddSheet`, `Delete` confirms & restores wallet balances)
- Modify: `fincent/lib/features/transactions/presentation/screens/transactions_screen.dart` (header + `List`/`Calendar` toggle + filter bar + active view)

### Task 6: Verification

- PowerShell line-count check confirming every created/modified widget & screen file is ≤ 150 lines.
- Check zero `package:sqflite` imports in `screens/` and `widgets/`.
- Manual syntax, import, and disposal check (no background `flutter analyze`).
