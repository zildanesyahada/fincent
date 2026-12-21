import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/navigation/app_page_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/onboarding_bottom_arch.dart';
import '../widgets/onboarding_hero_visual.dart';
import 'first_wallet_setup_screen.dart';

/// Getting Started screen matching FigCraft `01.2 - Getting Started`.
class GettingStartedScreen extends StatefulWidget {
  const GettingStartedScreen({super.key});

  @override
  State<GettingStartedScreen> createState() => _GettingStartedScreenState();
}

class _GettingStartedScreenState extends State<GettingStartedScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToFirstWallet() {
    Navigator.of(context).push(
      AppPageRoutes.sharedAxisHorizontalRoute<void>(
        const FirstWalletSetupScreen(),
      ),
    );
  }

  Widget _stagger(double begin, double end, Widget child) {
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(curve);

    return FadeTransition(
      opacity: curve,
      child: SlideTransition(position: slide, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final headlineStyle = GoogleFonts.poppins(
      fontSize: 34,
      height: 1.18,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.8,
      color: AppColors.textPrimary,
    );

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEEF2FF), Color(0xFFF6F7FB)],
            stops: [0.0, 0.55],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.space2xl,
                  AppConstants.space3xl,
                  AppConstants.space2xl,
                  0,
                ),
                child: _stagger(
                  0.0,
                  0.55,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Track Better,', style: headlineStyle),
                      Text(
                        'Save Smarter',
                        style: headlineStyle.copyWith(color: AppColors.primary),
                      ),
                      Text('Every Day', style: headlineStyle),
                      const SizedBox(height: 14),
                      Text(
                        'Manage wallets, budgets, and savings goals in one clean, distraction free space.',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          height: 1.55,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              _stagger(
                0.18,
                0.78,
                const RepaintBoundary(child: OnboardingHeroVisual()),
              ),
              const Spacer(),
              _stagger(
                0.38,
                1.0,
                RepaintBoundary(
                  child: OnboardingBottomArch(onGetStarted: _goToFirstWallet),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
