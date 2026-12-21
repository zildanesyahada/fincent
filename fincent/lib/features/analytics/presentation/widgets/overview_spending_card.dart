import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_icon_mapper.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/analytics_models.dart';
import 'spending_donut_painter.dart';

/// Card 3 of `06.1 - Overview`: Donut chart + right-side category legend.
class OverviewSpendingCard extends StatelessWidget {
  const OverviewSpendingCard({
    super.key,
    required this.totalSpent,
    required this.slices,
    this.isMasked = false,
  });

  final int totalSpent;
  final List<SpendingSlice> slices;
  final bool isMasked;

  @override
  Widget build(BuildContext context) {
    final centerText = isMasked
        ? 'Rp ••••'
        : CurrencyFormatter.formatCompactIdr(totalSpent);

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
          Text(
            'Spending Breakdown',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              SizedBox(
                width: 126,
                height: 126,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: SpendingDonutPainter(
                          slices: slices,
                          total: totalSpent,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 78,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(centerText, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary, fontFeatures: AppTextStyles.tabularFigures)),
                          ),
                          Text('Total Spent', style: GoogleFonts.poppins(fontSize: 9.5, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: slices.isEmpty
                    ? Text('No spending data yet for this month.', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary))
                    : Column(children: [
                        for (var i = 0; i < slices.length; i++) ...[
                          if (i > 0) const SizedBox(height: 8),
                          _SliceLegendRow(slice: slices[i]),
                        ],
                      ]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SliceLegendRow extends StatelessWidget {
  const _SliceLegendRow({required this.slice});

  final SpendingSlice slice;

  @override
  Widget build(BuildContext context) {
    final color = AppIconMapper.parseColor(slice.colorHex);

    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            slice.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Text(
          '${slice.roundedPercent}%',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            fontFeatures: AppTextStyles.tabularFigures,
          ),
        ),
      ],
    );
  }
}
