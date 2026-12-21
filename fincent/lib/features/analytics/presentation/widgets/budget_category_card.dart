import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_icon_mapper.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/analytics_models.dart';

/// Category budget card matching `06.2 - Budget` with status badge & `⋮` menu.
class BudgetCategoryCard extends StatelessWidget {
  const BudgetCategoryCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
    this.isMasked = false,
  });

  final BudgetItemModel item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isMasked;

  @override
  Widget build(BuildContext context) {
    final accent = AppIconMapper.parseColor(item.colorHex);
    final statusColor = switch (item.status) {
      BudgetStatus.over => AppColors.errorText,
      BudgetStatus.warning => AppColors.warningText,
      BudgetStatus.safe => AppColors.successText,
    };
    final barColor = switch (item.status) {
      BudgetStatus.over => AppColors.error,
      BudgetStatus.warning => AppColors.warning,
      BudgetStatus.safe => AppColors.success,
    };
    final statusLabel = switch (item.status) {
      BudgetStatus.over => 'Over Budget',
      BudgetStatus.warning => 'Warning',
      BudgetStatus.safe => 'Safe',
    };
    final spentText = isMasked ? 'Rp ••••' : CurrencyFormatter.formatIdr(item.spentAmount);
    final limitText = isMasked ? 'Rp ••••' : CurrencyFormatter.formatIdr(item.limitAmount);
    final footRight = isMasked ? 'Rp ••••' : (item.remaining < 0 ? '+${CurrencyFormatter.formatIdr(item.remaining.abs())} over' : '${CurrencyFormatter.formatIdr(item.remaining)} left');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  AppIconMapper.categoryIcon(item.iconName),
                  size: 18,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.categoryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      statusLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, size: 19, color: AppColors.textSecondary),
                onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit Budget')),
                  PopupMenuItem(value: 'delete', child: Text('Delete Budget')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: item.progress,
              minHeight: 6,
              backgroundColor: AppColors.surfaceSubtle,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '$spentText / $limitText',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    fontFeatures: AppTextStyles.tabularFigures,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                footRight,
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: item.remaining < 0 ? AppColors.errorText : AppColors.textPrimary,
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
