import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../constants/app_constants.dart';

/// Singleton SQLite configuration helper for Fincent (offline-first).
///
/// Always enables `PRAGMA foreign_keys = ON;` in [onConfigure] so both
/// newly created and reopened databases enforce referential integrity.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final dbPath = join(databasesPath, AppConstants.databaseName);

    return openDatabase(
      dbPath,
      version: AppConstants.databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON;');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE wallets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        balance INTEGER NOT NULL DEFAULT 0,
        color_hex TEXT NOT NULL DEFAULT '#4F46E5',
        icon_name TEXT NOT NULL DEFAULT 'shield',
        is_goal INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        color_hex TEXT NOT NULL,
        icon_name TEXT NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        amount INTEGER NOT NULL,
        wallet_id INTEGER NOT NULL,
        to_wallet_id INTEGER,
        category_id INTEGER,
        note TEXT,
        date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (wallet_id) REFERENCES wallets (id) ON DELETE RESTRICT,
        FOREIGN KEY (to_wallet_id) REFERENCES wallets (id) ON DELETE RESTRICT,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE SET NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        target_amount INTEGER NOT NULL,
        current_amount INTEGER NOT NULL DEFAULT 0,
        target_date TEXT,
        wallet_id INTEGER,
        color_hex TEXT NOT NULL DEFAULT '#4F46E5',
        icon_name TEXT NOT NULL DEFAULT 'savings',
        created_at TEXT NOT NULL,
        FOREIGN KEY (wallet_id) REFERENCES wallets (id) ON DELETE SET NULL
      );
    ''');

    await _createBudgetsTable(db);
    await _seedDefaultCategories(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createBudgetsTable(db);
    }
  }

  Future<void> _createBudgetsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        limit_amount INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        UNIQUE (category_id, month, year),
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE
      );
    ''');
  }

  Future<void> _seedDefaultCategories(Database db) async {
    const defaults = [
      {'name': 'Food & Dining', 'type': 'expense', 'color_hex': '#E11D48', 'icon_name': 'restaurant'},
      {'name': 'Transport', 'type': 'expense', 'color_hex': '#3B82F6', 'icon_name': 'directions_car'},
      {'name': 'Shopping', 'type': 'expense', 'color_hex': '#F59E0B', 'icon_name': 'shopping_bag'},
      {'name': 'Bills', 'type': 'expense', 'color_hex': '#64748B', 'icon_name': 'receipt'},
      {'name': 'Entertainment', 'type': 'expense', 'color_hex': '#7C3AED', 'icon_name': 'movie'},
      {'name': 'Salary', 'type': 'income', 'color_hex': '#10B981', 'icon_name': 'payments'},
      {'name': 'Bonus', 'type': 'income', 'color_hex': '#059669', 'icon_name': 'card_giftcard'},
    ];

    final batch = db.batch();
    for (final category in defaults) {
      batch.insert('categories', category);
    }
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
