import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Elevated 56x56 circular Quick Add (+) button matching FigCraft `702`.
class QuickAddFab extends StatelessWidget {
  const QuickAddFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary,
        boxShadow: [
          BoxShadow(
            color: Color(0x594F46E5), // #4F46E5 at 35% opacity
            offset: Offset(0, 6),
            blurRadius: 16,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: const SizedBox(
            width: 56,
            height: 56,
            child: Icon(
              Icons.add_rounded,
              color: AppColors.primaryContent,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
