import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/transaction_list_tile.dart';
import '../../data/transaction_model.dart';

/// Date-grouped transaction list matching FigCraft `1486`.
class TransactionsListView extends StatelessWidget {
  const TransactionsListView({
    super.key,
    required this.transactions,
    required this.onTapTransaction,
    this.hasActiveFilters = false,
    this.hasAnyTransactions = false,
    this.onResetFilters,
  });

  final List<TransactionModel> transactions;
  final ValueChanged<TransactionModel> onTapTransaction;
  final bool hasActiveFilters;
  final bool hasAnyTransactions;
  final VoidCallback? onResetFilters;

  String _groupLabel(String isoDate) {
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return isoDate;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(parsed.year, parsed.month, parsed.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Today, ${DateFormat('MMM d', 'en_US').format(target)}';
    if (diff == 1) return 'Yesterday, ${DateFormat('MMM d', 'en_US').format(target)}';
    return DateFormat('EEE, MMM d', 'en_US').format(target);
  }

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      if (hasActiveFilters || hasAnyTransactions) {
        return EmptyStateView(
          icon: Icons.filter_list_off_rounded,
          title: 'No matching transactions',
          message: 'Try adjusting your search or active filters.',
          actionLabel: hasActiveFilters ? 'Reset filters' : null,
          onAction: hasActiveFilters ? onResetFilters : null,
        );
      }
      return const EmptyStateView(
        icon: Icons.receipt_long_outlined,
        title: 'No transactions yet',
        message: 'Tap the + button below to record your first transaction.',
      );
    }

    final grouped = <String, List<TransactionModel>>{};
    for (final tx in transactions) {
      grouped.putIfAbsent(tx.date, () => []).add(tx);
    }
    final keys = grouped.keys.toList();

    return Column(
      children: [
        for (final dateKey in keys) ...[
          _DateGroupSection(
            label: _groupLabel(dateKey),
            items: grouped[dateKey]!,
            onTapTransaction: onTapTransaction,
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _DateGroupSection extends StatelessWidget {
  const _DateGroupSection({
    required this.label,
    required this.items,
    required this.onTapTransaction,
  });

  final String label;
  final List<TransactionModel> items;
  final ValueChanged<TransactionModel> onTapTransaction;

  @override
  Widget build(BuildContext context) {
    final net = items.fold<int>(0, (sum, t) {
      if (t.type == 'income') return sum + t.amount;
      if (t.type == 'expense') return sum - t.amount;
      return sum;
    });
    final netColor = net > 0
        ? AppColors.successText
        : net < 0
        ? AppColors.errorText
        : AppColors.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              if (net != 0)
                Text(
                  CurrencyFormatter.formatIdr(net, showSign: net > 0),
                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: netColor, fontFeatures: AppTextStyles.tabularFigures),
                ),
            ],
          ),
        ),
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: TransactionListTile(
              title: items[i].displayTitle,
              subtitle: items[i].displaySubtitle,
              type: items[i].type,
              amount: items[i].amount,
              onTap: () => onTapTransaction(items[i]),
            ),
          ),
        ],
      ],
    );
  }
}
