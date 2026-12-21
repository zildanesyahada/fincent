import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/main_bottom_nav.dart';
import 'features/ai_advisor/presentation/screens/ai_advisor_screen.dart';
import 'features/analytics/presentation/providers/analytics_provider.dart';
import 'features/analytics/presentation/screens/analytics_screen.dart';
import 'features/home/presentation/providers/home_provider.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/settings/presentation/screens/settings_screen.dart';
import 'features/splash/presentation/screens/splash_screen.dart';
import 'features/transactions/presentation/providers/transaction_provider.dart';
import 'features/transactions/presentation/screens/transactions_screen.dart';
import 'features/transactions/presentation/widgets/quick_add_sheet.dart';
import 'features/wallets/presentation/screens/wallets_screen.dart';

/// Root application widget for Fincent (MVP v1.0).
class FincentApp extends StatelessWidget {
  const FincentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}

/// Main 4-tab navigation shell shown after the splash/onboarding completes.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  late final HomeProvider _homeProvider;
  late final AnalyticsProvider _analyticsProvider;
  late final TransactionProvider _txProvider;

  @override
  void initState() {
    super.initState();
    _homeProvider = HomeProvider();
    _analyticsProvider = AnalyticsProvider(
      onDataChanged: () => _homeProvider.loadDashboard(),
    );
    _txProvider = TransactionProvider(
      onDataChanged: () {
        _homeProvider.loadDashboard();
        _analyticsProvider.loadAll();
      },
    );
  }

  @override
  void dispose() {
    _homeProvider.dispose();
    _analyticsProvider.dispose();
    _txProvider.dispose();
    super.dispose();
  }

  void _openAiAdvisor() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AiAdvisorScreen()),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  void _onQuickAdd() {
    showQuickAddSheet(context, provider: _txProvider);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _homeProvider,
      builder: (context, _) {
        final screens = [
          HomeScreen(
            provider: _homeProvider,
            onOpenAiAdvisor: _openAiAdvisor,
            onOpenSettings: _openSettings,
            onSeeAllWallets: () => setState(() => _currentIndex = 3),
            onSeeAllGoals: () {
              _analyticsProvider.setTab(AnalyticsTab.goals);
              setState(() => _currentIndex = 2);
            },
            onSeeAllTransactions: () => setState(() => _currentIndex = 1),
          ),
          TransactionsScreen(provider: _txProvider),
          AnalyticsScreen(
            provider: _analyticsProvider,
            isMasked: _homeProvider.isBalanceMasked,
          ),
          const WalletsScreen(),
        ];

        return Scaffold(
          body: IndexedStack(index: _currentIndex, children: screens),
          bottomNavigationBar: MainBottomNav(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            onQuickAdd: _onQuickAdd,
          ),
        );
      },
    );
  }
}
