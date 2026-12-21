import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/transaction_list_tile.dart';
import '../../data/dashboard_snapshot.dart';

/// Grouped Recent Transactions card matching FigCraft `702` with clean empty state.
class RecentTransactionsCard extends StatelessWidget {
  const RecentTransactionsCard({
    super.key,
    required this.transactions,
    required this.isMasked,
  });

  final List<RecentTransactionItem> transactions;
  final bool isMasked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: transactions.isEmpty
          ? const _EmptyTransactionsState()
          : Column(
              children: [
                for (var i = 0; i < transactions.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                  TransactionListTile(
                    title: transactions[i].title,
                    subtitle: [
                      transactions[i].categoryName,
                      transactions[i].walletName,
                      if (transactions[i].timeLabel.isNotEmpty)
                        transactions[i].timeLabel,
                    ].join(' • '),
                    type: transactions[i].type,
                    amount: transactions[i].amount,
                    isMasked: isMasked,
                  ),
                ],
              ],
            ),
    );
  }
}

class _EmptyTransactionsState extends StatelessWidget {
  const _EmptyTransactionsState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 22,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No transactions yet',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap the + button below to record your first income or expense.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
