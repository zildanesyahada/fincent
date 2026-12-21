import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/analytics_provider.dart';

/// 3-segment pill tab bar (`Overview` | `Budget` | `Goals`) for Analytics.
class AnalyticsSegmentedTabs extends StatelessWidget {
  const AnalyticsSegmentedTabs({
    super.key,
    required this.activeTab,
    required this.onChanged,
  });

  final AnalyticsTab activeTab;
  final ValueChanged<AnalyticsTab> onChanged;

  static const _tabs = [
    (AnalyticsTab.overview, 'Overview'),
    (AnalyticsTab.budget, 'Budget'),
    (AnalyticsTab.goals, 'Goals'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (final tab in _tabs)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(tab.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: activeTab == tab.$1
                        ? AppColors.surface
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: activeTab == tab.$1
                        ? const [
                            BoxShadow(
                              color: Color(0x0F0F172A),
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    tab.$2,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: activeTab == tab.$1
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: activeTab == tab.$1
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
