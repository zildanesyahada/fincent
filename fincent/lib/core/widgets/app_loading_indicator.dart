import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Reusable minimal loading indicator styled with Fincent brand tokens.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    super.key,
    this.size = 20,
    this.strokeWidth = 2.2,
    this.color = AppColors.primary,
  });

  final double size;
  final double strokeWidth;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        strokeCap: StrokeCap.round,
        valueColor: AlwaysStoppedAnimation<Color>(color),
        backgroundColor: AppColors.primarySoft,
      ),
    );
  }
}
