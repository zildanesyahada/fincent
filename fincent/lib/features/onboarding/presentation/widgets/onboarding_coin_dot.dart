import 'package:flutter/material.dart';

/// Decorative matte coin circle accent for the Getting Started hero visual.
class OnboardingCoinDot extends StatelessWidget {
  const OnboardingCoinDot({
    super.key,
    required this.size,
    required this.fill,
    required this.border,
  });

  final double size;
  final Color fill;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(color: border, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x330F172A),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
    );
  }
}
