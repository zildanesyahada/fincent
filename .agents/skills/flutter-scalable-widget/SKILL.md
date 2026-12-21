---
name: flutter-scalable-widget
description: Use when creating, editing, refactoring, or reviewing any Flutter UI screen or widget in the Fincent project
---

# Flutter Scalable Widget Guardrail (Fincent)

## Overview

Every UI screen and widget file in Fincent must stay small, declarative, and strictly decoupled from data access and business logic.

**Core principle:** If a widget file exceeds 150 lines, uses `_buildX()` helpers for distinct sections, or touches SQLite/calculations directly, it violates this guardrail and must be decomposed before finishing.

## Hard Rules (Non-Negotiable)

| Rule | Requirement |
| :--- | :--- |
| **Hard Line Limit** | Every widget file (screen or component) MUST be **≤ 150 lines** (including `import` lines, blanks, and comments). |
| **Decomposition Threshold** | When a widget file approaches **120–150 lines**, split distinct UI sections into separate `StatelessWidget` / `StatefulWidget` classes in their own files. **Never** use `_buildX()` helper methods in the same file as a substitute for widget files. |
| **Global Reusable Widgets** | Components reused across 2+ features go in `lib/core/widgets/`. |
| **Feature-Specific Widgets** | Components used by only 1 feature go in `lib/features/<feature_name>/presentation/widgets/`. |
| **Logic & Data Separation** | **Zero** SQLite queries (`sqflite`), balance calculations, formatters, or business logic inside widget files. Place persistence/queries in `data/` and state/logic in `presentation/providers/` (`Provider` / `ChangeNotifier`). |
| **UI Copy Language** | All user-facing UI copy MUST be in **English** (`en-US`). Keep IDR currency formatting in `id-ID` (`Rp 18.750.000`, integer only, never `,00`). |
| **Typography** | Use **Poppins** (`google_fonts` / app `TextTheme`) and apply `FontFeature.tabularFigures()` to numeric values (balances, dates, percentages). |
| **`const` & Nesting** | Use `const` constructors wherever possible. Keep widget tree nesting shallow (**~4–5 levels** inside a single `build()` method). |
| **Mandatory Verification** | Count the exact lines of **every** created or modified widget file before claiming completion. |

## Correct Example

```dart
// lib/features/home/presentation/widgets/hero_balance_card.dart
import 'package:flutter/material.dart';
import 'package:fincent/core/theme/app_colors.dart';
import 'package:fincent/core/utils/currency_formatter.dart';

class HeroBalanceCard extends StatelessWidget {
  const HeroBalanceCard({
    super.key,
    required this.totalBalance,
    required this.isMasked,
    required this.onToggleMask,
  });

  final int totalBalance;
  final bool isMasked;
  final VoidCallback onToggleMask;

  @override
  Widget build(BuildContext context) {
    final text = isMasked
        ? 'Rp ••••••••'
        : CurrencyFormatter.formatIdr(totalBalance);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.heroCardGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text, style: Theme.of(context).textTheme.headlineMedium),
          IconButton(
            onPressed: onToggleMask,
            icon: Icon(isMasked ? Icons.visibility_off : Icons.visibility),
          ),
        ],
      ),
    );
  }
}
```

## File Placement Quick Check

- Used on `home` AND `transactions`? → `lib/core/widgets/`
- Used only on `home`? → `lib/features/home/presentation/widgets/`
- Full screen route/tab? → `lib/features/<feature>/presentation/screens/`
- State, filtering, totals, orchestration? → `lib/features/<feature>/presentation/providers/`
- SQLite tables, models, repositories, DAOs? → `lib/features/<feature>/data/` (or `lib/core/database/` for DB config)

## Common Rationalizations — Do Not Negotiate

| Excuse | Reality |
| :--- | :--- |
| "Deadline is tight, one file is faster." | Monolithic screens slow down every future change and hide bugs. Splitting takes seconds. |
| "`_buildHeroCard()` keeps it clean in one file." | Private helper methods bypass Flutter's widget rebuild boundary, hide bloat, and violate the decomposition rule. Extract a widget class in a separate file. |
| "Just one quick `db.rawQuery()` in `initState`." | Mixing SQLite into widgets breaks testability and atomic balance sync. Put it in `data/` and expose state via `presentation/providers/`. |
| "It's 162 lines, close enough to 150." | 150 is a **hard limit including imports**. Extract a sub-widget until the file is ≤ 150 lines. |
| "I'll check line counts at the end of the project." | Count lines on every created/modified widget file before declaring any task done. |

## Red Flags — STOP and Refactor

- Any widget file with **> 150 lines** (or growing past 120 without a split plan).
- Methods named `_buildHeader()`, `_buildCard()`, `_buildItem()` returning complex widget trees.
- Importing `sqflite` or calling `DatabaseHelper` inside `presentation/screens/` or `presentation/widgets/`.
- Hardcoded Indonesian UI labels (use English copy; keep `Rp` formatting).
- Missing `const` on stateless widgets or deeply nested `Container → Padding → Column → Row → Container → ...` trees (> 5 levels).

## Mandatory Pre-Completion Verification

Run in PowerShell before declaring a UI task complete:

```powershell
Get-ChildItem -Recurse fincent/lib -Filter '*.dart' |
  Where-Object { $_.FullName -match 'widgets|screens' } |
  ForEach-Object {
    $lines = (Get-Content $_.FullName).Count
    "{0,4} lines  {1}" -f $lines, $_.FullName
  }
```

Confirm:
1. Every listed widget/screen file is **≤ 150 lines**.
2. Zero `sqflite` imports or business/balance calculations in `screens/` or `widgets/`.
3. `flutter analyze` exits with **0 issues**.
