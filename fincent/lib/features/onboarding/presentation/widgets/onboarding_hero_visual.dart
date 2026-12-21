import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'onboarding_coin_dot.dart';
import 'onboarding_hero_tiles.dart';
import 'onboarding_wallet_graphic.dart';

/// Hero illustration for Getting Started matching FigCraft `01.2`.
class OnboardingHeroVisual extends StatelessWidget {
  const OnboardingHeroVisual({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 290,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Transform.rotate(
            angle: -8 * math.pi / 180,
            child: const OnboardingWalletGraphic(),
          ),
          const Positioned(
            top: 22,
            right: 26,
            child: FloatingBarChartTile(),
          ),
          const Positioned(
            bottom: 18,
            left: 34,
            child: FloatingSavingsRingTile(),
          ),
          const Positioned(
            top: 52,
            left: 50,
            child: OnboardingCoinDot(
              size: 26,
              fill: Color(0xFFA7F3D0),
              border: Color(0xFF10B981),
            ),
          ),
          const Positioned(
            bottom: 54,
            right: 52,
            child: OnboardingCoinDot(
              size: 36,
              fill: Color(0xFFFDE68A),
              border: Color(0xFFF59E0B),
            ),
          ),
        ],
      ),
    );
  }
}
