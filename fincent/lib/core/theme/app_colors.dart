import 'package:flutter/material.dart';

/// Indigo Modern design system color tokens for Fincent (MVP v1.0).
class AppColors {
  const AppColors._();

  // Brand & primary
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryHover = Color(0xFF4338CA);
  static const Color primarySoft = Color(0xFFEEF0FF);
  static const Color primaryContent = Color(0xFFFFFFFF);
  static const Color deepSlate = Color(0xFF1E293B);

  // Neutral canvas & surfaces
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF1F5F9);

  // Typography
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);

  // Borders
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderSubtle = Color(0xFFF1F5F9);

  // Semantic colors
  static const Color success = Color(0xFF10B981);
  static const Color successText = Color(0xFF059669);
  static const Color successSoft = Color(0xFFECFDF5);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningText = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFFFBEB);

  static const Color error = Color(0xFFEF4444);
  static const Color errorText = Color(0xFFE11D48);
  static const Color errorSoft = Color(0xFFFEF2F2);

  static const Color info = Color(0xFF3B82F6);
  static const Color infoSoft = Color(0xFFEFF6FF);

  // Gradients
  static const LinearGradient heroCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E293B), Color(0xFF2D3654), Color(0xFF4F46E5)],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient goalsBannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E293B), Color(0xFF262E48), Color(0xFF3D4585)],
    stops: [0.0, 0.65, 1.0],
  );
}
