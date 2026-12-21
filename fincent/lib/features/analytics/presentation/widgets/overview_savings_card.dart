import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/analytics_models.dart';
import 'savings_ring_painter.dart';

/// Card 1 of `06.1 - Overview`: Monthly Savings Rate circular gauge.
class OverviewSavingsCard extends StatelessWidget {
  const OverviewSavingsCard({
    super.key,
    required this.data,
    required this.selectedMonth,
    this.isMasked = false,
  });

  final AnalyticsOverviewData data;
  final DateTime selectedMonth;
  final bool isMasked;

  @override
  Widget build(BuildContext context) {
    final net = data.currentNet;
    final netColor = net >= 0 ? AppColors.successText : AppColors.errorText;
    final ringColor = data.currentIncome <= 0
        ? AppColors.border
        : net >= 0
        ? AppColors.primary
        : AppColors.error;
    final pctLabel = data.currentIncome <= 0
        ? '0%'
        : '${data.savingsRatePercent.round().clamp(-999, 999)}%';
    final netText = isMasked
        ? 'Rp ••••••'
        : CurrencyFormatter.formatIdr(net, showSign: net > 0);
    final incomeText = isMasked
        ? 'Rp ••••••'
        : CurrencyFormatter.formatIdr(data.currentIncome);
    final prevMonthName = DateFormat('MMM', 'en_US')
        .format(DateTime(selectedMonth.year, selectedMonth.month - 1));
    final diff = (data.savingsRatePercent - data.prevSavingsRatePercent).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 82,
            height: 82,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: SavingsRingPainter(
                      value: data.clampedRingValue,
                      color: ringColor,
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    pctLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      fontFeatures: AppTextStyles.tabularFigures,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monthly Savings Rate',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    netText,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: netColor,
                      fontFeatures: AppTextStyles.tabularFigures,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$pctLabel of $incomeText income',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontFeatures: AppTextStyles.tabularFigures,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data.hasPrevMonthData
                      ? '${diff >= 0 ? '↑ +' : '↓ '}$diff% vs $prevMonthName (${data.prevSavingsRatePercent.round()}%)'
                      : 'No data yet for $prevMonthName',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: !data.hasPrevMonthData
                        ? AppColors.textTertiary
                        : diff >= 0
                        ? AppColors.successText
                        : AppColors.errorText,
                    fontFeatures: AppTextStyles.tabularFigures,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
