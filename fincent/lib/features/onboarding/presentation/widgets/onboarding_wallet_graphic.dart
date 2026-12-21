import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Minimalist dark navy-to-indigo wallet card used in Getting Started hero.
class OnboardingWalletGraphic extends StatelessWidget {
  const OnboardingWalletGraphic({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 190,
      height: 126,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF3730A3)],
          stops: [0.0, 0.55, 1.0],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x380F172A),
            blurRadius: 32,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 24,
            left: 22,
            child: Container(
              width: 72,
              height: 12,
              decoration: BoxDecoration(
                color: const Color(0x33FFFFFF),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
          Positioned(
            top: 44,
            left: 22,
            child: Container(
              width: 48,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0x1FFFFFFF),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Positioned(
            top: 44,
            right: 0,
            child: Container(
              width: 56,
              height: 38,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(10),
                ),
              ),
              alignment: const Alignment(-0.35, 0),
              child: const CircleAvatar(radius: 5, backgroundColor: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
