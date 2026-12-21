import '../../wallets/data/wallet_model.dart';

/// Lightweight preview model for the Home Savings Goals card.
class GoalPreview {
  const GoalPreview({
    required this.name,
    required this.currentAmount,
    required this.targetAmount,
  });

  final String name;
  final int currentAmount;
  final int targetAmount;

  double get progress {
    if (targetAmount <= 0) return 0;
    return (currentAmount / targetAmount).clamp(0.0, 1.0);
  }

  int get percentage => (progress * 100).round();
}

/// Lightweight preview model for a row in Recent Transactions.
class RecentTransactionItem {
  const RecentTransactionItem({
    required this.id,
    required this.title,
    required this.categoryName,
    required this.walletName,
    required this.type,
    required this.amount,
    required this.timeLabel,
  });

  final int id;
  final String title;
  final String categoryName;
  final String walletName;
  final String type;
  final int amount;
  final String timeLabel;
}

/// Aggregated state rendered on the Home Dashboard.
class DashboardSnapshot {
  const DashboardSnapshot({
    this.totalBalance = 0,
    this.monthlyIncome = 0,
    this.monthlyExpense = 0,
    this.wallets = const [],
    this.topGoal,
    this.recentTransactions = const [],
  });

  final int totalBalance;
  final int monthlyIncome;
  final int monthlyExpense;
  final List<WalletModel> wallets;
  final GoalPreview? topGoal;
  final List<RecentTransactionItem> recentTransactions;
}
