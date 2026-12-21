import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/home_provider.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_section_header.dart';
import '../widgets/goals_preview_card.dart';
import '../widgets/hero_balance_card.dart';
import '../widgets/recent_transactions_card.dart';
import '../widgets/wallets_preview_strip.dart';

/// Home Dashboard matching FigCraft frame `702` (`02.1 - Home Dashboard`).
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.provider,
    this.onOpenAiAdvisor,
    this.onOpenSettings,
    this.onSeeAllWallets,
    this.onSeeAllGoals,
    this.onSeeAllTransactions,
  });

  final HomeProvider? provider;
  final VoidCallback? onOpenAiAdvisor;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onSeeAllWallets;
  final VoidCallback? onSeeAllGoals;
  final VoidCallback? onSeeAllTransactions;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeProvider _provider;
  late final bool _ownsProvider;

  @override
  void initState() {
    super.initState();
    _ownsProvider = widget.provider == null;
    _provider = widget.provider ?? HomeProvider();
    _provider.loadDashboard();
  }

  @override
  void dispose() {
    if (_ownsProvider) _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _provider,
          builder: (context, _) {
            final data = _provider.snapshot;
            final masked = _provider.isBalanceMasked;

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _provider.loadDashboard,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceLg,
                  AppConstants.spaceSm,
                  AppConstants.spaceLg,
                  104,
                ),
                children: [
                  DashboardHeader(
                    onOpenAiAdvisor: widget.onOpenAiAdvisor,
                    onOpenSettings: widget.onOpenSettings,
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  HeroBalanceCard(
                    totalBalance: data.totalBalance,
                    monthlyIncome: data.monthlyIncome,
                    monthlyExpense: data.monthlyExpense,
                    isMasked: masked,
                    onToggleMask: _provider.toggleBalanceMask,
                  ),
                  const SizedBox(height: AppConstants.sectionGap),
                  DashboardSectionHeader(
                    title: 'My Wallets',
                    onAction: widget.onSeeAllWallets,
                  ),
                  const SizedBox(height: 10),
                  WalletsPreviewStrip(wallets: data.wallets, isMasked: masked),
                  const SizedBox(height: AppConstants.sectionGap),
                  DashboardSectionHeader(
                    title: 'Savings Goals',
                    onAction: widget.onSeeAllGoals,
                  ),
                  const SizedBox(height: 10),
                  GoalsPreviewCard(goal: data.topGoal, isMasked: masked),
                  const SizedBox(height: AppConstants.sectionGap),
                  DashboardSectionHeader(
                    title: 'Recent Transactions',
                    onAction: widget.onSeeAllTransactions,
                  ),
                  const SizedBox(height: 10),
                  RecentTransactionsCard(
                    transactions: data.recentTransactions,
                    isMasked: masked,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
