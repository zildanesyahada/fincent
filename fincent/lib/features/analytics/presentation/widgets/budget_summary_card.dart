import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';

/// Monthly budget summary card for `06.2 - Budget`.
class BudgetSummaryCard extends StatelessWidget {
  const BudgetSummaryCard({
    super.key,
    required this.month,
    required this.totalSpent,
    required this.totalLimit,
    required this.daysLeft,
    this.isMasked = false,
  });

  final DateTime month;
  final int totalSpent;
  final int totalLimit;
  final int daysLeft;
  final bool isMasked;

  @override
  Widget build(BuildContext context) {
    final monthName = DateFormat('MMMM', 'en_US').format(month);
    final ratio = totalLimit <= 0 ? 0.0 : totalSpent / totalLimit;
    final pct = (ratio * 100).round();
    final remaining = totalLimit - totalSpent;
    final isOver = remaining < 0;

    final spentText = isMasked
        ? 'Rp ••••••'
        : CurrencyFormatter.formatIdr(totalSpent);
    final limitText = isMasked
        ? 'Rp ••••••'
        : CurrencyFormatter.formatIdr(totalLimit);
    final statusFooter = isMasked
        ? 'Rp ••••'
        : isOver
        ? '+${CurrencyFormatter.formatIdr(remaining.abs())} over'
        : '${CurrencyFormatter.formatIdr(remaining)} remaining';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$monthName Budget',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '$pct% Used',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isOver ? AppColors.errorText : AppColors.primary,
                  fontFeatures: AppTextStyles.tabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '$spentText / $limitText',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                fontFeatures: AppTextStyles.tabularFigures,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: AppColors.surfaceSubtle,
              valueColor: AlwaysStoppedAnimation<Color>(
                isOver ? AppColors.error : AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                statusFooter,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isOver ? AppColors.errorText : AppColors.successText,
                  fontFeatures: AppTextStyles.tabularFigures,
                ),
              ),
              Text(
                '$daysLeft days left',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                  fontFeatures: AppTextStyles.tabularFigures,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
