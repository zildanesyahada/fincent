import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';

/// Compact monthly Income | Expense | Net card matching FigCraft `1486`.
class TransactionsSummaryCard extends StatelessWidget {
  const TransactionsSummaryCard({
    super.key,
    required this.income,
    required this.expense,
    required this.net,
  });

  final int income;
  final int expense;
  final int net;

  @override
  Widget build(BuildContext context) {
    final netPrefix = net > 0 ? '+' : '';
    final netText = '$netPrefix${CurrencyFormatter.formatCompactIdr(net)}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryMetric(
              label: 'Income',
              value: '+${CurrencyFormatter.formatCompactIdr(income)}',
              color: AppColors.successText,
            ),
          ),
          Container(width: 1, height: 28, color: AppColors.border),
          Expanded(
            child: _SummaryMetric(
              label: 'Expense',
              value: '-${CurrencyFormatter.formatCompactIdr(expense)}',
              color: AppColors.errorText,
            ),
          ),
          Container(width: 1, height: 28, color: AppColors.border),
          Expanded(
            child: _SummaryMetric(
              label: 'Net',
              value: netText,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: AppTextStyles.tabularFigures,
          ),
        ),
      ],
    );
  }
}
