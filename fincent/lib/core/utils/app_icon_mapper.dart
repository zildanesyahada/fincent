import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Maps SQLite `icon_name` and `color_hex` strings to Flutter icons/colors.
class AppIconMapper {
  const AppIconMapper._();

  static Color parseColor(String? hex, {Color fallback = AppColors.primary}) {
    if (hex == null || hex.isEmpty) return fallback;
    final clean = hex.replaceFirst('#', '');
    final value = int.tryParse(clean.length == 6 ? 'FF$clean' : clean, radix: 16);
    return value == null ? fallback : Color(value);
  }

  static IconData walletIcon(String? iconName) {
    return switch (iconName) {
      'smartphone' => Icons.smartphone_rounded,
      'layers' => Icons.layers_outlined,
      _ => Icons.shield_outlined,
    };
  }

  static IconData categoryIcon(String? iconName) {
    return switch (iconName) {
      'restaurant' => Icons.restaurant_rounded,
      'directions_car' => Icons.directions_car_outlined,
      'shopping_bag' => Icons.shopping_bag_outlined,
      'receipt' => Icons.bolt_rounded,
      'movie' => Icons.play_arrow_outlined,
      'payments' => Icons.payments_outlined,
      'card_giftcard' => Icons.card_giftcard_outlined,
      _ => Icons.grid_view_rounded,
    };
  }
}
