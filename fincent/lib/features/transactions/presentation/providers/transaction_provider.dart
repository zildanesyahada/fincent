import 'package:flutter/foundation.dart';

import '../../../wallets/data/wallet_model.dart';
import '../../../wallets/data/wallet_repository.dart';
import '../../data/transaction_model.dart';
import '../../data/transaction_repository.dart';

enum TransactionsViewMode { list, calendar }

/// State provider for transaction history, filters, calendar, and Quick Add.
class TransactionProvider extends ChangeNotifier {
  TransactionProvider({
    TransactionRepository? repository,
    WalletRepository? walletRepository,
    this.onDataChanged,
  }) : _repository = repository ?? TransactionRepository(),
       _walletRepository = walletRepository ?? WalletRepository();

  final TransactionRepository _repository;
  final WalletRepository _walletRepository;
  final VoidCallback? onDataChanged;

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDay = DateTime.now();
  TransactionsViewMode _viewMode = TransactionsViewMode.list;
  String? _typeFilter;
  int? _walletIdFilter;
  int? _categoryIdFilter;
  String _searchQuery = '';
  bool _isLoading = false;

  List<TransactionModel> _transactions = const [];
  List<WalletModel> _wallets = const [];
  List<CategoryModel> _categories = const [];

  DateTime get selectedMonth => _selectedMonth;
  DateTime get selectedDay => _selectedDay;
  TransactionsViewMode get viewMode => _viewMode;
  String? get typeFilter => _typeFilter;
  int? get walletIdFilter => _walletIdFilter;
  int? get categoryIdFilter => _categoryIdFilter;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;

  List<TransactionModel> get transactions => _transactions;
  List<WalletModel> get wallets => _wallets;
  List<CategoryModel> get categories => _categories;

  int get monthlyIncome => _transactions
      .where((t) => t.type == 'income')
      .fold<int>(0, (sum, t) => sum + t.amount);

  int get monthlyExpense => _transactions
      .where((t) => t.type == 'expense')
      .fold<int>(0, (sum, t) => sum + t.amount);

  int get monthlyNet => monthlyIncome - monthlyExpense;

  List<CategoryModel> categoriesForType(String type) =>
      _categories.where((c) => c.type == type).toList();

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait<Object>([
        _walletRepository.getActiveWallets(),
        _repository.getCategories(),
        _repository.getTransactions(
          year: _selectedMonth.year,
          month: _selectedMonth.month,
          type: _typeFilter,
          walletId: _walletIdFilter,
          categoryId: _categoryIdFilter,
          search: _searchQuery,
        ),
      ]);
      _wallets = results[0] as List<WalletModel>;
      _categories = results[1] as List<CategoryModel>;
      _transactions = results[2] as List<TransactionModel>;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setViewMode(TransactionsViewMode mode) {
    if (_viewMode == mode) return;
    _viewMode = mode;
    notifyListeners();
  }

  void setSelectedDay(DateTime day) {
    _selectedDay = DateTime(day.year, day.month, day.day);
    notifyListeners();
  }

  Future<void> changeMonth(int delta) async {
    _selectedMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + delta,
    );
    _selectedDay = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    await loadAll();
  }

  Future<void> setMonth(DateTime month) async {
    _selectedMonth = DateTime(month.year, month.month);
    _selectedDay = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    await loadAll();
  }

  Future<void> setTypeFilter(String? type) async {
    _typeFilter = type;
    await loadAll();
  }

  Future<void> setWalletFilter(int? walletId) async {
    _walletIdFilter = walletId;
    await loadAll();
  }

  Future<void> setCategoryFilter(int? categoryId) async {
    _categoryIdFilter = categoryId;
    await loadAll();
  }

  Future<void> setSearchQuery(String query) async {
    _searchQuery = query;
    await loadAll();
  }

  Future<void> addTransaction(TransactionModel tx) async {
    await _repository.insertTransaction(tx);
    await loadAll();
    onDataChanged?.call();
  }

  Future<void> updateTransaction(
    TransactionModel oldTx,
    TransactionModel newTx,
  ) async {
    await _repository.updateTransaction(oldTx, newTx);
    await loadAll();
    onDataChanged?.call();
  }

  Future<void> deleteTransaction(TransactionModel tx) async {
    await _repository.deleteTransaction(tx);
    await loadAll();
    onDataChanged?.call();
  }
}
