import '../../../core/database/database_helper.dart';
import 'wallet_model.dart';

/// Repository for multi-wallet SQLite operations.
class WalletRepository {
  WalletRepository({DatabaseHelper? dbHelper})
    : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  /// Inserts a new wallet and returns its generated primary key.
  Future<int> insertWallet(WalletModel wallet) async {
    final db = await _dbHelper.database;
    return db.insert('wallets', wallet.toMap());
  }

  /// Creates the initial onboarding wallet with sensible visual defaults.
  Future<int> createFirstWallet({
    required String name,
    required String type,
    required int balance,
  }) async {
    final trimmed = name.trim().isEmpty ? 'Main Wallet' : name.trim();
    final wallet = WalletModel(
      name: trimmed,
      type: type,
      balance: balance,
      colorHex: switch (type) {
        'E-Wallet' => '#10B981',
        'Cash' => '#3B82F6',
        _ => '#4F46E5',
      },
      iconName: switch (type) {
        'E-Wallet' => 'smartphone',
        'Cash' => 'layers',
        _ => 'shield',
      },
      createdAt: DateTime.now().toIso8601String(),
    );
    return insertWallet(wallet);
  }

  /// Returns all non-archived, non-goal wallets used in Total Balance.
  Future<List<WalletModel>> getActiveWallets() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'wallets',
      where: 'is_goal = 0 AND is_archived = 0',
      orderBy: 'id ASC',
    );
    return rows.map(WalletModel.fromMap).toList();
  }
}
