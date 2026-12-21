import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Option descriptor rendered inside [AppDropdownMenu].
class AppDropdownOption<T> {
  const AppDropdownOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.trailingText,
    this.icon,
    this.iconColor,
    this.iconBgColor,
  });

  final T value;
  final String label;
  final String? subtitle;
  final String? trailingText;
  final IconData? icon;
  final Color? iconColor;
  final Color? iconBgColor;
}

/// Reusable anchored dropdown menu (no nested bottom sheet or dark scrim).
class AppDropdownMenu<T> extends StatelessWidget {
  const AppDropdownMenu({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
    required this.child,
    this.menuWidth = 248,
    this.maxHeight = 240,
  });

  final List<AppDropdownOption<T>> options;
  final T? selectedValue;
  final ValueChanged<T> onSelected;
  final Widget child;
  final double menuWidth;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      alignmentOffset: const Offset(0, 6),
      style: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(AppColors.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(8),
        shadowColor: const WidgetStatePropertyAll(Color(0x1F0F172A)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 6)),
        minimumSize: WidgetStatePropertyAll(Size(menuWidth, 0)),
        maximumSize: WidgetStatePropertyAll(Size(menuWidth, maxHeight)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
      menuChildren: [
        for (final opt in options)
          _itemButton(opt, opt.value == selectedValue, () => onSelected(opt.value)),
      ],
      builder: (_, controller, _) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusScope.of(context).unfocus();
          controller.isOpen ? controller.close() : controller.open();
        },
        child: child,
      ),
    );
  }

  Widget _itemButton(AppDropdownOption<T> opt, bool selected, VoidCallback onTap) {
    final badgeColor = opt.iconColor ?? AppColors.primary;
    final badgeBg = opt.iconBgColor ?? badgeColor.withValues(alpha: 0.12);

    return MenuItemButton(
      onPressed: onTap,
      style: ButtonStyle(
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
        backgroundColor: WidgetStatePropertyAll(selected ? const Color(0xFFEEF2FF) : Colors.transparent),
        overlayColor: const WidgetStatePropertyAll(Color(0xFFF1F5F9)),
        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
      ),
      child: Row(
        children: [
          if (opt.icon != null) ...[
            Container(
              width: 30, height: 30,
              decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(8)),
              child: Icon(opt.icon, size: 16, color: badgeColor),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  opt.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (opt.subtitle != null)
                  Text(
                    opt.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
          if (opt.trailingText != null) ...[
            const SizedBox(width: 8),
            Text(
              opt.trailingText!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                fontFeatures: AppTextStyles.tabularFigures,
              ),
            ),
          ],
          if (selected) ...[
            const SizedBox(width: 6),
            const Icon(Icons.check_rounded, size: 17, color: AppColors.primary),
          ],
        ],
      ),
    );
  }
}
