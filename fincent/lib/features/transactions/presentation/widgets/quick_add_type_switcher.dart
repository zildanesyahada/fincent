import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

/// 3-segment transaction type switcher matching FigCraft `1342`/`2441`/`2620`.
class QuickAddTypeSwitcher extends StatelessWidget {
  const QuickAddTypeSwitcher({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  final String selectedType;
  final ValueChanged<String> onChanged;

  static const _items = [
    ('expense', 'Expense', Color(0xFFF43F5E)),
    ('income', 'Income', AppColors.success),
    ('transfer', 'Transfer', AppColors.primary),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in _items)
            _SegmentButton(
              label: item.$2,
              activeColor: item.$3,
              selected: selectedType == item.$1,
              onTap: () => onChanged(item.$1),
            ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.activeColor,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color activeColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.primaryContent : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
