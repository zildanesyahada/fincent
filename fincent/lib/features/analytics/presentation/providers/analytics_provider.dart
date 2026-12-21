import 'package:flutter/foundation.dart';

import '../../../transactions/data/transaction_model.dart';
import '../../data/analytics_models.dart';
import '../../data/analytics_repository.dart';

enum AnalyticsTab { overview, budget, goals }

/// State provider powering Analytics `Overview`, `Budget`, and `Goals` tabs.
class AnalyticsProvider extends ChangeNotifier {
  AnalyticsProvider({AnalyticsRepository? repository, this.onDataChanged})
    : _repository = repository ?? AnalyticsRepository();

  final AnalyticsRepository _repository;
  final VoidCallback? onDataChanged;

  AnalyticsTab _activeTab = AnalyticsTab.overview;
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  bool _isLoading = false;

  AnalyticsOverviewData _overview = const AnalyticsOverviewData();
  List<BudgetItemModel> _budgets = const [];
  List<GoalModel> _goals = const [];
  List<CategoryModel> _expenseCategories = const [];

  AnalyticsTab get activeTab => _activeTab;
  DateTime get selectedMonth => _selectedMonth;
  bool get isLoading => _isLoading;
  AnalyticsOverviewData get overview => _overview;
  List<BudgetItemModel> get budgets => _budgets;
  List<GoalModel> get goals => _goals;
  List<CategoryModel> get expenseCategories => _expenseCategories;

  int get totalBudgetLimit => _budgets.fold<int>(0, (s, b) => s + b.limitAmount);
  int get totalBudgetSpent => _budgets.fold<int>(0, (s, b) => s + b.spentAmount);

  int get daysLeftInSelectedMonth {
    final now = DateTime.now();
    final lastDay = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
    if (_selectedMonth.year == now.year && _selectedMonth.month == now.month) {
      return (lastDay - now.day).clamp(0, lastDay);
    }
    if (_selectedMonth.isAfter(DateTime(now.year, now.month))) return lastDay;
    return 0;
  }

  void setTab(AnalyticsTab tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    notifyListeners();
  }

  Future<void> setMonth(DateTime month) async {
    _selectedMonth = DateTime(month.year, month.month);
    await loadAll();
  }

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait<Object>([
        _repository.loadOverview(_selectedMonth),
        _repository.loadBudgets(_selectedMonth),
        _repository.loadGoals(),
        _repository.getExpenseCategories(),
      ]);
      _overview = results[0] as AnalyticsOverviewData;
      _budgets = results[1] as List<BudgetItemModel>;
      _goals = results[2] as List<GoalModel>;
      _expenseCategories = results[3] as List<CategoryModel>;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveBudget({required int categoryId, required int limitAmount}) async {
    await _repository.upsertBudget(
      categoryId: categoryId,
      month: _selectedMonth.month,
      year: _selectedMonth.year,
      limitAmount: limitAmount,
    );
    await loadAll();
    onDataChanged?.call();
  }

  Future<void> deleteBudget(int id) async {
    await _repository.deleteBudget(id);
    await loadAll();
    onDataChanged?.call();
  }

  Future<void> saveGoal(GoalModel goal) async {
    await _repository.saveGoal(goal);
    await loadAll();
    onDataChanged?.call();
  }

  Future<void> depositGoal(int goalId, int amount) async {
    await _repository.depositGoal(goalId, amount);
    await loadAll();
    onDataChanged?.call();
  }

  Future<void> deleteGoal(int id) async {
    await _repository.deleteGoal(id);
    await loadAll();
    onDataChanged?.call();
  }
}
