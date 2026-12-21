/// Single monthly point inside the 6-Month Cash Flow grouped bar chart.
class CashFlowMonthPoint {
  const CashFlowMonthPoint({
    required this.month,
    required this.income,
    required this.expense,
    this.isSelected = false,
  });

  final DateTime month;
  final int income;
  final int expense;
  final bool isSelected;
}

/// Aggregated spending slice inside the Overview Donut Chart.
class SpendingSlice {
  const SpendingSlice({
    this.categoryId,
    required this.name,
    required this.colorHex,
    required this.iconName,
    required this.amount,
    required this.percentage,
    this.isOthers = false,
  });

  final int? categoryId;
  final String name;
  final String colorHex;
  final String iconName;
  final int amount;
  final double percentage;
  final bool isOthers;

  int get roundedPercent => percentage.round();
}

/// Aggregated data for the `06.1 - Overview` sub-tab.
class AnalyticsOverviewData {
  const AnalyticsOverviewData({
    this.currentIncome = 0,
    this.currentExpense = 0,
    this.prevIncome = 0,
    this.prevExpense = 0,
    this.hasPrevMonthData = false,
    this.cashFlowPoints = const [],
    this.spendingSlices = const [],
  });

  final int currentIncome;
  final int currentExpense;
  final int prevIncome;
  final int prevExpense;
  final bool hasPrevMonthData;
  final List<CashFlowMonthPoint> cashFlowPoints;
  final List<SpendingSlice> spendingSlices;

  int get currentNet => currentIncome - currentExpense;
  int get prevNet => prevIncome - prevExpense;

  double get savingsRatePercent {
    if (currentIncome <= 0) return 0;
    return (currentNet / currentIncome) * 100;
  }

  double get clampedRingValue => (savingsRatePercent / 100).clamp(0.0, 1.0);

  double get prevSavingsRatePercent {
    if (prevIncome <= 0) return 0;
    return (prevNet / prevIncome) * 100;
  }
}

enum BudgetStatus { safe, warning, over }

/// Category budget entry enriched with real SQLite spent amount.
class BudgetItemModel {
  const BudgetItemModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.colorHex,
    required this.iconName,
    required this.month,
    required this.year,
    required this.limitAmount,
    required this.spentAmount,
  });

  final int id;
  final int categoryId;
  final String categoryName;
  final String colorHex;
  final String iconName;
  final int month;
  final int year;
  final int limitAmount;
  final int spentAmount;

  double get ratio => limitAmount <= 0 ? 0 : spentAmount / limitAmount;
  double get progress => ratio.clamp(0.0, 1.0);
  int get percentUsed => (ratio * 100).round();
  int get remaining => limitAmount - spentAmount;

  BudgetStatus get status {
    if (ratio > 1.0) return BudgetStatus.over;
    if (ratio >= 0.75) return BudgetStatus.warning;
    return BudgetStatus.safe;
  }
}

/// Savings goal model backed by the existing SQLite `goals` table.
class GoalModel {
  const GoalModel({
    this.id,
    required this.name,
    required this.targetAmount,
    this.currentAmount = 0,
    this.targetDate,
    this.colorHex = '#4F46E5',
    this.iconName = 'savings',
    required this.createdAt,
  });

  final int? id;
  final String name;
  final int targetAmount;
  final int currentAmount;
  final String? targetDate;
  final String colorHex;
  final String iconName;
  final String createdAt;

  double get progress =>
      targetAmount <= 0 ? 0 : (currentAmount / targetAmount).clamp(0.0, 1.0);
  int get percent => (progress * 100).round();

  factory GoalModel.fromMap(Map<String, Object?> map) {
    return GoalModel(
      id: (map['id'] as num?)?.toInt(),
      name: map['name'] as String? ?? 'Savings Goal',
      targetAmount: (map['target_amount'] as num?)?.toInt() ?? 0,
      currentAmount: (map['current_amount'] as num?)?.toInt() ?? 0,
      targetDate: map['target_date'] as String?,
      colorHex: map['color_hex'] as String? ?? '#4F46E5',
      iconName: map['icon_name'] as String? ?? 'savings',
      createdAt: map['created_at'] as String? ?? '',
    );
  }
}
