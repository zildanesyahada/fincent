import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

/// Compact bordered pill button with leading icon, active state, and chevron.
class PickerPillButton extends StatelessWidget {
  const PickerPillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.borderColor,
    this.isActive = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final Color borderColor;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveBorder = isActive ? AppColors.primary : borderColor;
    final pill = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primarySoft : background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: effectiveBorder,
          width: isActive ? 1.8 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: isActive ? AppColors.primary : color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.primary : color,
              ),
            ),
          ),
          Icon(
            isActive
                ? Icons.keyboard_arrow_up_rounded
                : Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: isActive ? AppColors.primary : color,
          ),
        ],
      ),
    );

    if (onTap == null) return pill;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: pill,
      ),
    );
  }
}
