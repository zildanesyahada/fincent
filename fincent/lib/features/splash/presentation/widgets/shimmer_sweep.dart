import 'package:flutter/material.dart';

/// Applies a single subtle light-shimmer sweep across [child].
///
/// [progress] runs from `0.0` (before sweep) to `1.0` (after sweep).
class ShimmerSweep extends StatelessWidget {
  const ShimmerSweep({
    super.key,
    required this.progress,
    required this.child,
  });

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0.0 || progress >= 1.0) {
      return child;
    }

    final slide = -1.2 + (progress * 2.4);

    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (bounds) {
        return LinearGradient(
          begin: Alignment(slide - 0.5, -0.2),
          end: Alignment(slide + 0.5, 0.2),
          colors: const [
            Colors.transparent,
            Color(0x99FFFFFF),
            Colors.transparent,
          ],
          stops: const [0.25, 0.5, 0.75],
        ).createShader(bounds);
      },
      child: child,
    );
  }
}
