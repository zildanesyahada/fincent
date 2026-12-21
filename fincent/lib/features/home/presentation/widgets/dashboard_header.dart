import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

/// Top bar matching FigCraft `702` with time-aware greeting and quick actions.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    this.onOpenAiAdvisor,
    this.onOpenSettings,
    this.now,
  });

  final VoidCallback? onOpenAiAdvisor;
  final VoidCallback? onOpenSettings;
  final DateTime? now;

  String _greetingText() {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _greetingText(),
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              AppConstants.appName,
              style: GoogleFonts.poppins(
                fontSize: 22,
                height: 1.2,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              onPressed: onOpenAiAdvisor,
              icon: const Icon(
                Icons.auto_awesome_outlined,
                color: AppColors.primary,
                size: 22,
              ),
              tooltip: 'AI Advisor',
            ),
            IconButton(
              onPressed: onOpenSettings,
              icon: const Icon(
                Icons.settings_outlined,
                color: AppColors.textPrimary,
                size: 22,
              ),
              tooltip: 'Settings',
            ),
          ],
        ),
      ],
    );
  }
}
