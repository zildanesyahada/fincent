import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import 'shimmer_sweep.dart';

/// 3-stage staggered brand lockup animation driven by one [AnimationController]:
/// 1. `0%–35%`: Logo fades in with a soft bounce (`easeOutBack`).
/// 2. `35%–70%`: Logo glides left as "Fincent" slides out from its side.
/// 3. `70%–100%`: Subtle shimmer sweep glides across the lockup once.
class AnimatedBrandLockup extends StatelessWidget {
  const AnimatedBrandLockup({super.key, required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final logoOpacity = CurvedAnimation(
      parent: controller,
      curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
    );
    final logoScale = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(
        parent: controller,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOutBack),
      ),
    );
    final wordmarkReveal = CurvedAnimation(
      parent: controller,
      curve: const Interval(0.35, 0.70, curve: Curves.easeOutCubic),
    );
    final wordmarkSlide = Tween<Offset>(
      begin: const Offset(-0.35, 0),
      end: Offset.zero,
    ).animate(wordmarkReveal);
    final shimmerProgress = CurvedAnimation(
      parent: controller,
      curve: const Interval(0.70, 1.0, curve: Curves.easeInOut),
    );

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return ShimmerSweep(
          progress: shimmerProgress.value,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              FadeTransition(
                opacity: logoOpacity,
                child: ScaleTransition(
                  scale: logoScale,
                  child: Image.asset(
                    AppAssets.fincentLogoPng,
                    width: 60,
                    height: 60,
                    fit: BoxFit.contain,
                    semanticLabel: '${AppConstants.appName} logo',
                  ),
                ),
              ),
              ClipRect(
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: wordmarkReveal.value,
                  child: Padding(
                    padding: const EdgeInsets.only(left: AppConstants.spaceXs),
                    child: FadeTransition(
                      opacity: wordmarkReveal,
                      child: SlideTransition(
                        position: wordmarkSlide,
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
