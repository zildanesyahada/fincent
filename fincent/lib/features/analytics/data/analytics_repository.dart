import '../../../core/database/database_helper.dart';
import '../../../core/utils/date_formatter.dart';
import '../../transactions/data/transaction_model.dart';
import 'analytics_models.dart';

/// SQLite repository powering Analytics (`Overview`, `Budget`, `Goals`).
///
/// Strictly excludes `transfer`, wallet `initialBalance`, archived wallets,
/// and Goal wallets (`is_goal = 1`) from Income, Expense, and Cash Flow.
class AnalyticsRepository {
  AnalyticsRepository({DatabaseHelper? dbHelper})
    : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  Future<(int income, int expense)> _monthTotals(DateTime month) async {
    final db = await _dbHelper.database;
    final startIso = DateFormatter.formatIsoDate(DateTime(month.year, month.month, 1));
    final endIso = DateFormatter.formatIsoDate(DateTime(month.year, month.month + 1, 0));
    final rows = await db.rawQuery('''
      SELECT
        COALESCE(SUM(CASE WHEN t.type = 'income' THEN t.amount ELSE 0 END), 0) AS income,
        COALESCE(SUM(CASE WHEN t.type = 'expense' THEN t.amount ELSE 0 END), 0) AS expense
      FROM transactions t
      INNER JOIN wallets w ON t.wallet_id = w.id
      WHERE t.date >= ? AND t.date <= ?
        AND t.type IN ('income', 'expense')
        AND w.is_goal = 0 AND w.is_archived = 0;
    ''', [startIso, endIso]);
    return (
      (rows.first['income'] as num?)?.toInt() ?? 0,
      (rows.first['expense'] as num?)?.toInt() ?? 0,
    );
  }

  Future<AnalyticsOverviewData> loadOverview(DateTime month) async {
    final db = await _dbHelper.database;
    final (currInc, currExp) = await _monthTotals(month);
    final prevMonth = DateTime(month.year, month.month - 1);
    final (prevInc, prevExp) = await _monthTotals(prevMonth);

    final cashFlow = <CashFlowMonthPoint>[];
    for (var offset = -5; offset <= 0; offset++) {
      final m = DateTime(month.year, month.month + offset);
      final (inc, exp) = await _monthTotals(m);
      cashFlow.add(CashFlowMonthPoint(month: m, income: inc, expense: exp, isSelected: offset == 0));
    }

    final startIso = DateFormatter.formatIsoDate(DateTime(month.year, month.month, 1));
    final endIso = DateFormatter.formatIsoDate(DateTime(month.year, month.month + 1, 0));
    final rows = await db.rawQuery('''
      SELECT t.category_id, COALESCE(c.name, 'Uncategorized') AS name,
             COALESCE(c.color_hex, '#64748B') AS color_hex,
             COALESCE(c.icon_name, 'other') AS icon_name,
             SUM(t.amount) AS total_amount
      FROM transactions t
      INNER JOIN wallets w ON t.wallet_id = w.id
      LEFT JOIN categories c ON t.category_id = c.id
      WHERE t.date >= ? AND t.date <= ? AND t.type = 'expense'
        AND w.is_goal = 0 AND w.is_archived = 0
      GROUP BY t.category_id, COALESCE(c.name, 'Uncategorized'),
               COALESCE(c.color_hex, '#64748B'), COALESCE(c.icon_name, 'other')
      ORDER BY total_amount DESC;
    ''', [startIso, endIso]);

    final allSlices = rows.map((r) {
      final amt = (r['total_amount'] as num?)?.toInt() ?? 0;
      return SpendingSlice(
        categoryId: (r['category_id'] as num?)?.toInt(),
        name: r['name'] as String? ?? 'Uncategorized',
        colorHex: r['color_hex'] as String? ?? '#64748B',
        iconName: r['icon_name'] as String? ?? 'other',
        amount: amt,
        percentage: currExp > 0 ? (amt / currExp) * 100 : 0.0,
      );
    }).toList();

    final slices = allSlices.length <= 5
        ? allSlices
        : [
            ...allSlices.take(4),
            SpendingSlice(
              name: 'Others',
              colorHex: '#94A3B8',
              iconName: 'other',
              amount: allSlices.skip(4).fold<int>(0, (s, e) => s + e.amount),
              percentage: currExp > 0
                  ? (allSlices.skip(4).fold<int>(0, (s, e) => s + e.amount) / currExp) * 100
                  : 0.0,
              isOthers: true,
            ),
          ];

    return AnalyticsOverviewData(
      currentIncome: currInc,
      currentExpense: currExp,
      prevIncome: prevInc,
      prevExpense: prevExp,
      hasPrevMonthData: prevInc > 0 || prevExp > 0,
      cashFlowPoints: cashFlow,
      spendingSlices: slices,
    );
  }

  Future<List<CategoryModel>> getExpenseCategories() async {
    final db = await _dbHelper.database;
    final rows = await db.query('categories', where: "type = 'expense'", orderBy: 'id ASC');
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<List<BudgetItemModel>> loadBudgets(DateTime month) async {
    final db = await _dbHelper.database;
    final startIso = DateFormatter.formatIsoDate(DateTime(month.year, month.month, 1));
    final endIso = DateFormatter.formatIsoDate(DateTime(month.year, month.month + 1, 0));
    final rows = await db.rawQuery('''
      SELECT b.id, b.category_id, b.month, b.year, b.limit_amount,
             COALESCE(c.name, 'Uncategorized') AS category_name,
             COALESCE(c.color_hex, '#4F46E5') AS color_hex,
             COALESCE(c.icon_name, 'other') AS icon_name,
             COALESCE((
               SELECT SUM(t.amount) FROM transactions t
               INNER JOIN wallets w ON t.wallet_id = w.id
               WHERE t.category_id = b.category_id AND t.type = 'expense'
                 AND t.date >= ? AND t.date <= ?
                 AND w.is_goal = 0 AND w.is_archived = 0
             ), 0) AS spent_amount
      FROM budgets b
      LEFT JOIN categories c ON b.category_id = c.id
      WHERE b.month = ? AND b.year = ?
      ORDER BY b.id ASC;
    ''', [startIso, endIso, month.month, month.year]);
    return rows.map((r) => BudgetItemModel(
      id: (r['id'] as num?)?.toInt() ?? 0,
      categoryId: (r['category_id'] as num?)?.toInt() ?? 0,
      categoryName: r['category_name'] as String? ?? 'Uncategorized',
      colorHex: r['color_hex'] as String? ?? '#4F46E5',
      iconName: r['icon_name'] as String? ?? 'other',
      month: (r['month'] as num?)?.toInt() ?? month.month,
      year: (r['year'] as num?)?.toInt() ?? month.year,
      limitAmount: (r['limit_amount'] as num?)?.toInt() ?? 0,
      spentAmount: (r['spent_amount'] as num?)?.toInt() ?? 0,
    )).toList();
  }

  Future<void> upsertBudget({required int categoryId, required int month, required int year, required int limitAmount}) async {
    final db = await _dbHelper.database;
    final existing = await db.query('budgets', where: 'category_id = ? AND month = ? AND year = ?', whereArgs: [categoryId, month, year]);
    if (existing.isNotEmpty) {
      await db.update('budgets', {'limit_amount': limitAmount}, where: 'id = ?', whereArgs: [existing.first['id']]);
    } else {
      await db.insert('budgets', {'category_id': categoryId, 'month': month, 'year': year, 'limit_amount': limitAmount, 'created_at': DateTime.now().toIso8601String()});
    }
  }

  Future<void> deleteBudget(int id) async {
    final db = await _dbHelper.database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<GoalModel>> loadGoals() async {
    final db = await _dbHelper.database;
    final rows = await db.query('goals', orderBy: 'id ASC');
    return rows.map(GoalModel.fromMap).toList();
  }

  Future<void> saveGoal(GoalModel goal) async {
    final db = await _dbHelper.database;
    final map = {'name': goal.name, 'target_amount': goal.targetAmount, 'current_amount': goal.currentAmount, 'target_date': goal.targetDate, 'color_hex': goal.colorHex, 'icon_name': goal.iconName, 'created_at': goal.createdAt};
    if (goal.id == null) { await db.insert('goals', map); } else { await db.update('goals', map, where: 'id = ?', whereArgs: [goal.id]); }
  }

  Future<void> depositGoal(int goalId, int addAmount) async {
    final db = await _dbHelper.database;
    await db.rawUpdate('UPDATE goals SET current_amount = current_amount + ? WHERE id = ?;', [addAmount, goalId]);
  }

  Future<void> deleteGoal(int id) async {
    final db = await _dbHelper.database;
    await db.delete('goals', where: 'id = ?', whereArgs: [id]);
  }
}
