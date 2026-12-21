import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../data/transaction_model.dart';
import '../providers/transaction_provider.dart';
import 'quick_add_sheet.dart';

/// Opens a bottom sheet showing transaction details with Edit & Delete actions.
Future<void> showTransactionDetailSheet(
  BuildContext context, {
  required TransactionModel transaction,
  required TransactionProvider provider,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppConstants.radiusSheetTop),
      ),
    ),
    builder: (_) => _TransactionDetailSheet(
      transaction: transaction,
      provider: provider,
    ),
  );
}

class _TransactionDetailSheet extends StatelessWidget {
  const _TransactionDetailSheet({
    required this.transaction,
    required this.provider,
  });

  final TransactionModel transaction;
  final TransactionProvider provider;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete Transaction?'),
        content: const Text(
          'Your wallet balance will be automatically restored.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await provider.deleteTransaction(transaction);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';
    final isTransfer = transaction.type == 'transfer';
    final accent = isIncome
        ? AppColors.successText
        : isTransfer
        ? AppColors.primary
        : AppColors.errorText;
    final amountText = isTransfer
        ? CurrencyFormatter.formatIdr(transaction.amount)
        : CurrencyFormatter.formatIdr(
            isIncome ? transaction.amount : -transaction.amount,
            showSign: isIncome,
          );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              transaction.displayTitle,
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              amountText,
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: accent,
                fontFeatures: AppTextStyles.tabularFigures,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${transaction.displaySubtitle} • ${DateFormatter.formatHeaderDate(transaction.parsedDate)}',
              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      showQuickAddSheet(context, provider: provider, initialTransaction: transaction);
                    },
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.error),
                    onPressed: () => _confirmDelete(context),
                    icon: const Icon(Icons.delete_outline_rounded, size: 17),
                    label: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
