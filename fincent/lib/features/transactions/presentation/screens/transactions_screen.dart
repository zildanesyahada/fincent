import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_detail_sheet.dart';
import '../widgets/transactions_calendar_view.dart';
import '../widgets/transactions_filter_bar.dart';
import '../widgets/transactions_list_view.dart';
import '../widgets/transactions_summary_card.dart';
import '../widgets/transactions_view_toggle.dart';

/// Transactions screen with List & Calendar toggle matching FigCraft `1486`/`888`.
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key, this.provider});

  final TransactionProvider? provider;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  late final TransactionProvider _provider;
  late final bool _ownsProvider;

  @override
  void initState() {
    super.initState();
    _ownsProvider = widget.provider == null;
    _provider = widget.provider ?? TransactionProvider();
    _provider.loadAll();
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
            final isList = _provider.viewMode == TransactionsViewMode.list;
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _provider.loadAll,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceLg,
                  AppConstants.spaceMd,
                  AppConstants.spaceLg,
                  104,
                ),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Transactions',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TransactionsViewToggle(
                        isList: isList,
                        onSelect: _provider.setViewMode,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TransactionsFilterBar(provider: _provider),
                  const SizedBox(height: 12),
                  if (isList) ...[
                    TransactionsSummaryCard(
                      income: _provider.monthlyIncome,
                      expense: _provider.monthlyExpense,
                      net: _provider.monthlyNet,
                    ),
                    const SizedBox(height: 16),
                    TransactionsListView(
                      transactions: _provider.transactions,
                      hasActiveFilters: _provider.hasActiveFilters,
                      hasAnyTransactions: _provider.hasAnyTransactions,
                      onResetFilters: _provider.resetFilters,
                      onTapTransaction: (tx) => showTransactionDetailSheet(
                        context,
                        transaction: tx,
                        provider: _provider,
                      ),
                    ),
                  ] else
                    TransactionsCalendarView(
                      selectedMonth: _provider.selectedMonth,
                      selectedDay: _provider.selectedDay,
                      transactions: _provider.transactions,
                      onChangeMonth: _provider.changeMonth,
                      onSelectDay: _provider.setSelectedDay,
                      onTapTransaction: (tx) => showTransactionDetailSheet(
                        context,
                        transaction: tx,
                        provider: _provider,
                      ),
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
