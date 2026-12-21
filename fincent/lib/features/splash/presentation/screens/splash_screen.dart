import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/navigation/app_page_routes.dart';
import '../../../onboarding/presentation/screens/getting_started_screen.dart';
import '../widgets/coin_splash_lockup.dart';

/// Clean white startup splash screen matching FigCraft `01.1 - Splash Screen`.
///
/// Delays the 2.4s coin-bounce animation until after the first frame paints
/// so cold starts always begin cleanly on solid `#FFFFFF` at `value == 0.0`.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.onInitialize,
    this.nextScreen,
    this.duration = const Duration(milliseconds: 2400),
  });

  /// Optional async hook for future SQLite / service initialization.
  final Future<void> Function()? onInitialize;

  /// Optional destination override (defaults to [GettingStartedScreen]).
  final Widget? nextScreen;

  /// Total duration of the coin-bounce splash animation.
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 0.0,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      if (!mounted) return;
      await _bootstrapAndNavigate();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      precacheImage(const AssetImage(AppAssets.fincentLogoPng), context);
    }
  }

  Future<void> _bootstrapAndNavigate() async {
    final initTask = widget.onInitialize?.call() ?? _initPlaceholder();
    await Future.wait<void>([
      initTask,
      _controller.forward(from: 0.0).orCancel.catchError((_) {}),
    ]);
    if (!mounted) return;
    _navigateNext();
  }

  Future<void> _initPlaceholder() async {
    // Placeholder async hook for local SQLite initialization.
  }

  void _navigateNext() {
    final target = widget.nextScreen ?? const GettingStartedScreen();
    Navigator.of(context).pushReplacement(
      AppPageRoutes.fadeSlideUpRoute<void>(target),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFFFF),
        body: SafeArea(
          child: Center(
            child: Hero(
              tag: 'fincent_brand_logo',
              child: RepaintBoundary(
                child: Material(
                  type: MaterialType.transparency,
                  child: CoinSplashLockup(animation: _controller),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
