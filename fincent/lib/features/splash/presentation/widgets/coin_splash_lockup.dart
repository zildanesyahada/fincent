import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import 'fincent_coin_logo_painter.dart';

/// Assembles the bouncing-coin Fincent logo and slides out the wordmark.
class CoinSplashLockup extends StatelessWidget {
  const CoinSplashLockup({super.key, required this.animation});

  final Animation<double> animation;

  static const double _logoCanvasSize = 140;
  static const double _shiftLeft = -56;

  double _revealProgress(double progress) {
    if (progress <= 0.65) return 0.0;
    if (progress >= 0.85) return 1.0;
    return Curves.easeOutCubic.transform((progress - 0.65) / 0.20);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = _revealProgress(animation.value);

        return SizedBox(
          width: 240,
          height: _logoCanvasSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.translate(
                offset: Offset(_shiftLeft * t, 0),
                child: SizedBox(
                  width: _logoCanvasSize,
                  height: _logoCanvasSize,
                  child: CustomPaint(
                    painter: FincentCoinLogoPainter(progress: animation.value),
                  ),
                ),
              ),
              Positioned(
                left: 96,
                child: ClipRect(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: t,
                    child: Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(-18 * (1 - t), 3),
                        child: Text(
                          AppConstants.appName,
                          style: GoogleFonts.poppins(
                            fontSize: 30,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.6,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
