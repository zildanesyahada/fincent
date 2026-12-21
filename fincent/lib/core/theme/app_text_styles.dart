import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Poppins typography scale with mandatory tabular figures for metrics.
class AppTextStyles {
  const AppTextStyles._();

  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static TextStyle heroBalance = GoogleFonts.poppins(
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.84,
    color: AppColors.primaryContent,
    fontFeatures: tabularFigures,
  );

  static TextStyle screenTitle = GoogleFonts.poppins(
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
    color: AppColors.textPrimary,
  );

  static TextStyle kpiValue = GoogleFonts.poppins(
    fontSize: 18,
    height: 1.25,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.36,
    color: AppColors.textPrimary,
    fontFeatures: tabularFigures,
  );

  static TextStyle sectionTitle = GoogleFonts.poppins(
    fontSize: 14,
    height: 1.35,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.14,
    color: AppColors.textPrimary,
  );

  static TextStyle cardTitle = GoogleFonts.poppins(
    fontSize: 13,
    height: 1.35,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle bodySm = GoogleFonts.poppins(
    fontSize: 12,
    height: 1.5,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static TextStyle caption = GoogleFonts.poppins(
    fontSize: 11,
    height: 1.45,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.11,
    color: AppColors.textSecondary,
  );

  static TextStyle microLabel = GoogleFonts.poppins(
    fontSize: 10,
    height: 1.4,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: AppColors.textTertiary,
  );
}
