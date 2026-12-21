import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_dropdown_menu.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../transactions/presentation/widgets/filter_chip_button.dart';
import '../providers/analytics_provider.dart';
import '../widgets/add_budget_sheet.dart';
import '../widgets/add_goal_sheet.dart';
import '../widgets/analytics_goals_tab.dart';
import '../widgets/analytics_segmented_tabs.dart';
import '../widgets/budget_category_card.dart';
import '../widgets/budget_summary_card.dart';
import '../widgets/overview_cash_flow_card.dart';
import '../widgets/overview_savings_card.dart';
import '../widgets/overview_spending_card.dart';

/// Analytics screen with `Overview` | `Budget` | `Goals` (FigCraft `06`/`07`).
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key, this.provider, this.isMasked = false});

  final AnalyticsProvider? provider;
  final bool isMasked;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  late final AnalyticsProvider _provider;
  late final bool _ownsProvider;

  @override
  void initState() {
    super.initState();
    _ownsProvider = widget.provider == null;
    _provider = widget.provider ?? AnalyticsProvider();
    _provider.loadAll();
  }

  @override
  void dispose() {
    if (_ownsProvider) _provider.dispose();
    super.dispose();
  }

  Widget _buildHeaderAction() {
    if (_provider.activeTab == AnalyticsTab.budget) {
      return TextButton(
        onPressed: () => showAddBudgetSheet(context, provider: _provider),
        child: Text('+ Budget', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
      );
    }
    if (_provider.activeTab == AnalyticsTab.goals) {
      return TextButton(
        onPressed: () => showAddGoalSheet(context, provider: _provider),
        child: Text('+ Goal', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
      );
    }
    final sel = _provider.selectedMonth;
    return AppDropdownMenu<DateTime>(
      options: [for (var m = 1; m <= 12; m++) AppDropdownOption(value: DateTime(sel.year, m), label: DateFormatter.formatMonthYear(DateTime(sel.year, m)), icon: Icons.calendar_today_outlined, iconColor: AppColors.primary)],
      selectedValue: DateTime(sel.year, sel.month),
      onSelected: _provider.setMonth,
      menuWidth: 190,
      child: FilterChipButton(label: DateFormatter.formatMonthYear(sel), highlighted: true),
    );
  }

  Widget _buildTabContent() {
    final masked = widget.isMasked;
    if (_provider.activeTab == AnalyticsTab.overview) {
      final ov = _provider.overview;
      return Column(children: [
        OverviewSavingsCard(data: ov, selectedMonth: _provider.selectedMonth, isMasked: masked),
        const SizedBox(height: 12),
        OverviewCashFlowCard(points: ov.cashFlowPoints),
        const SizedBox(height: 12),
        OverviewSpendingCard(totalSpent: ov.currentExpense, slices: ov.spendingSlices, isMasked: masked),
      ]);
    }
    if (_provider.activeTab == AnalyticsTab.budget) {
      final budgets = _provider.budgets;
      if (budgets.isEmpty) {
        return EmptyStateView(
          icon: Icons.pie_chart_outline_rounded,
          title: 'No budgets yet',
          message: 'Set monthly spending limits per category for this month.',
          actionLabel: '+ Create New Budget',
          onAction: () => showAddBudgetSheet(context, provider: _provider),
        );
      }
      return Column(children: [
        BudgetSummaryCard(month: _provider.selectedMonth, totalSpent: _provider.totalBudgetSpent, totalLimit: _provider.totalBudgetLimit, daysLeft: _provider.daysLeftInSelectedMonth, isMasked: masked),
        const SizedBox(height: 12),
        for (var i = 0; i < budgets.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          BudgetCategoryCard(
            item: budgets[i], isMasked: masked,
            onEdit: () => showAddBudgetSheet(context, provider: _provider, editing: budgets[i]),
            onDelete: () => _provider.deleteBudget(budgets[i].id),
          ),
        ],
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(onPressed: () => showAddBudgetSheet(context, provider: _provider), style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primary), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: const Text('+ Create New Budget')),
        ),
      ]);
    }
    return AnalyticsGoalsTab(provider: _provider, isMasked: masked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _provider,
          builder: (_, _) => RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _provider.loadAll,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppConstants.spaceLg, AppConstants.spaceMd, AppConstants.spaceLg, 104),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Analytics', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    _buildHeaderAction(),
                  ],
                ),
                const SizedBox(height: 12),
                AnalyticsSegmentedTabs(activeTab: _provider.activeTab, onChanged: _provider.setTab),
                const SizedBox(height: 14),
                _buildTabContent(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
