import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import 'transaction_model.dart';

/// Repository for transaction CRUD with atomic SQLite wallet balance sync.
class TransactionRepository {
  TransactionRepository({DatabaseHelper? dbHelper})
    : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  Future<List<CategoryModel>> getCategories({String? type}) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'categories',
      where: type != null ? 'type = ?' : null,
      whereArgs: type != null ? [type] : null,
      orderBy: 'id ASC',
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<List<TransactionModel>> getTransactions({
    required int year,
    required int month,
    String? type,
    int? walletId,
    int? categoryId,
    String? search,
  }) async {
    final db = await _dbHelper.database;
    final prefix =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}%';

    final where = <String>['t.date LIKE ?'];
    final args = <Object?>[prefix];

    if (type != null && type.isNotEmpty) {
      where.add('t.type = ?');
      args.add(type);
    }
    if (walletId != null) {
      where.add('(t.wallet_id = ? OR t.to_wallet_id = ?)');
      args.addAll([walletId, walletId]);
    }
    if (categoryId != null) {
      where.add('t.category_id = ?');
      args.add(categoryId);
    }
    final query = search?.trim() ?? '';
    if (query.isNotEmpty) {
      where.add("(COALESCE(t.note, '') LIKE ? OR COALESCE(c.name, '') LIKE ?)");
      args.addAll(['%$query%', '%$query%']);
    }

    final rows = await db.rawQuery('''
      SELECT
        t.*,
        w.name AS wallet_name,
        tw.name AS to_wallet_name,
        c.name AS category_name
      FROM transactions t
      LEFT JOIN wallets w ON t.wallet_id = w.id
      LEFT JOIN wallets tw ON t.to_wallet_id = tw.id
      LEFT JOIN categories c ON t.category_id = c.id
      WHERE ${where.join(' AND ')}
      ORDER BY t.date DESC, t.id DESC;
    ''', args);

    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<bool> hasAnyTransactions() async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery('SELECT 1 FROM transactions LIMIT 1;');
    return rows.isNotEmpty;
  }

  Future<int> insertTransaction(TransactionModel tx) async {
    final db = await _dbHelper.database;
    return db.transaction<int>((txn) async {
      final id = await txn.insert('transactions', tx.toDbMap());
      await _applyBalanceEffect(txn, tx, reverse: false);
      return id;
    });
  }

  Future<void> updateTransaction(
    TransactionModel oldTx,
    TransactionModel newTx,
  ) async {
    final db = await _dbHelper.database;
    await db.transaction<void>((txn) async {
      await _applyBalanceEffect(txn, oldTx, reverse: true);
      await txn.update(
        'transactions',
        newTx.toDbMap(),
        where: 'id = ?',
        whereArgs: [oldTx.id],
      );
      await _applyBalanceEffect(txn, newTx, reverse: false);
    });
  }

  Future<void> deleteTransaction(TransactionModel tx) async {
    final db = await _dbHelper.database;
    await db.transaction<void>((txn) async {
      await _applyBalanceEffect(txn, tx, reverse: true);
      await txn.delete('transactions', where: 'id = ?', whereArgs: [tx.id]);
    });
  }

  Future<void> _applyBalanceEffect(
    Transaction txn,
    TransactionModel tx, {
    required bool reverse,
  }) async {
    final sign = reverse ? -1 : 1;
    final amount = tx.amount;

    if (tx.type == 'income') {
      await _adjustWallet(txn, tx.walletId, amount * sign);
    } else if (tx.type == 'expense') {
      await _adjustWallet(txn, tx.walletId, -amount * sign);
    } else if (tx.type == 'transfer') {
      await _adjustWallet(txn, tx.walletId, -amount * sign);
      if (tx.toWalletId != null) {
        await _adjustWallet(txn, tx.toWalletId!, amount * sign);
      }
    }
  }

  Future<void> _adjustWallet(Transaction txn, int walletId, int delta) async {
    await txn.rawUpdate(
      'UPDATE wallets SET balance = balance + ? WHERE id = ?;',
      [delta, walletId],
    );
  }
}
