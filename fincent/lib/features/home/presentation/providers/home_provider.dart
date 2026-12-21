import 'package:flutter/foundation.dart';

import '../../data/dashboard_snapshot.dart';
import '../../data/home_repository.dart';

/// State provider for the Home dashboard feature.
class HomeProvider extends ChangeNotifier {
  HomeProvider({HomeRepository? repository})
    : _repository = repository ?? HomeRepository();

  final HomeRepository _repository;

  bool _isBalanceMasked = false;
  bool _isLoading = false;
  DashboardSnapshot _snapshot = const DashboardSnapshot();

  bool get isBalanceMasked => _isBalanceMasked;
  bool get isLoading => _isLoading;
  DashboardSnapshot get snapshot => _snapshot;

  void toggleBalanceMask() {
    _isBalanceMasked = !_isBalanceMasked;
    notifyListeners();
  }

  Future<void> loadDashboard() async {
    _isLoading = true;
    notifyListeners();
    try {
      _snapshot = await _repository.loadDashboard();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
