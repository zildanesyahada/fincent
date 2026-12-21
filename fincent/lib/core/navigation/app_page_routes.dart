import 'package:flutter/material.dart';

/// Reusable custom page routes for Fincent's onboarding flow.
class AppPageRoutes {
  const AppPageRoutes._();

  /// Lightweight fade transition (~400ms, easeOutCubic).
  /// Avoids double-sliding against `GettingStartedScreen`'s staggered entrance.
  static Route<T> fadeSlideUpRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 400),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );

        return FadeTransition(opacity: curved, child: child);
      },
    );
  }

  /// Synchronized horizontal shared-axis transition (~400ms, easeInOutCubic).
  /// Used for `GettingStartedScreen` -> `FirstWalletSetupScreen` (forward & back).
  static Route<T> sharedAxisHorizontalRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 400),
      reverseTransitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        final enterCurve = CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOutCubic,
        );
        final exitCurve = CurvedAnimation(
          parent: secondaryAnimation,
          curve: Curves.easeInOutCubic,
        );

        final enterSlide = Tween<Offset>(
          begin: const Offset(0.18, 0),
          end: Offset.zero,
        ).animate(enterCurve);
        final exitSlide = Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.12, 0),
        ).animate(exitCurve);

        return SlideTransition(
          position: exitSlide,
          child: FadeTransition(
            opacity: Tween<double>(begin: 1.0, end: 0.0).animate(exitCurve),
            child: SlideTransition(
              position: enterSlide,
              child: FadeTransition(opacity: enterCurve, child: child),
            ),
          ),
        );
      },
    );
  }

  /// Dashboard entrance: fade in + subtle scale 0.96 -> 1.0 (~450ms).
  /// Used for `FirstWalletSetupScreen` -> `AppShell`.
  static Route<T> dashboardEnterRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        final scale = Tween<double>(begin: 0.96, end: 1.0).animate(curved);

        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(scale: scale, child: child),
        );
      },
    );
  }
}
