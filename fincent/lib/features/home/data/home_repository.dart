import '../../../core/database/database_helper.dart';
import '../../wallets/data/wallet_model.dart';
import 'dashboard_snapshot.dart';

/// Repository for Home dashboard SQLite queries.
class HomeRepository {
  HomeRepository({DatabaseHelper? dbHelper})
    : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  /// Loads aggregated dashboard metrics strictly from local SQLite.
  ///
  /// Total Balance sums non-goal, non-archived wallets (`is_goal = 0`).
  Future<DashboardSnapshot> loadDashboard({DateTime? referenceDate}) async {
    final db = await _dbHelper.database;
    final now = referenceDate ?? DateTime.now();
    final monthPrefix =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';

    final walletRows = await db.query(
      'wallets',
      where: 'is_goal = 0 AND is_archived = 0',
      orderBy: 'id ASC',
    );
    final wallets = walletRows.map(WalletModel.fromMap).toList();
    final totalBalance = wallets.fold<int>(0, (sum, w) => sum + w.balance);

    final summaryRows = await db.rawQuery('''
      SELECT
        COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END), 0) AS income,
        COALESCE(SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END), 0) AS expense
      FROM transactions
      WHERE date LIKE ? AND type IN ('income', 'expense');
    ''', ['$monthPrefix%']);

    final income = (summaryRows.first['income'] as num?)?.toInt() ?? 0;
    final expense = (summaryRows.first['expense'] as num?)?.toInt() ?? 0;

    final goalRows = await db.query('goals', orderBy: 'id ASC', limit: 1);
    GoalPreview? topGoal;
    if (goalRows.isNotEmpty) {
      final row = goalRows.first;
      topGoal = GoalPreview(
        name: row['name'] as String? ?? 'Savings Goal',
        currentAmount: (row['current_amount'] as num?)?.toInt() ?? 0,
        targetAmount: (row['target_amount'] as num?)?.toInt() ?? 0,
      );
    }

    final txRows = await db.rawQuery('''
      SELECT
        t.id,
        t.type,
        t.amount,
        t.note,
        t.created_at,
        COALESCE(c.name, 'Uncategorized') AS category_name,
        COALESCE(w.name, 'Wallet') AS wallet_name
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      LEFT JOIN wallets w ON t.wallet_id = w.id
      ORDER BY t.date DESC, t.id DESC
      LIMIT 5;
    ''');

    final recent = txRows.map((row) {
      final createdAt = row['created_at'] as String? ?? '';
      final parsed = DateTime.tryParse(createdAt);
      final timeLabel = parsed == null
          ? ''
          : '${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
      final note = (row['note'] as String?)?.trim() ?? '';
      final categoryName = row['category_name'] as String? ?? 'Uncategorized';

      return RecentTransactionItem(
        id: (row['id'] as num?)?.toInt() ?? 0,
        title: note.isNotEmpty ? note : categoryName,
        categoryName: categoryName,
        walletName: row['wallet_name'] as String? ?? 'Wallet',
        type: row['type'] as String? ?? 'expense',
        amount: (row['amount'] as num?)?.toInt() ?? 0,
        timeLabel: timeLabel,
      );
    }).toList();

    return DashboardSnapshot(
      totalBalance: totalBalance,
      monthlyIncome: income,
      monthlyExpense: expense,
      wallets: wallets,
      topGoal: topGoal,
      recentTransactions: recent,
    );
  }
}
