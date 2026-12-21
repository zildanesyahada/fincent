import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

/// Horizontal Fincent logo mark + wordmark lockup matching FigCraft 01.1.
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          AppAssets.fincentLogoPng,
          width: 60,
          height: 60,
          fit: BoxFit.contain,
          semanticLabel: '${AppConstants.appName} logo',
        ),
        const SizedBox(width: AppConstants.spaceXs),
        Text(
          AppConstants.appName,
          style: GoogleFonts.poppins(
            fontSize: 30,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.6,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
