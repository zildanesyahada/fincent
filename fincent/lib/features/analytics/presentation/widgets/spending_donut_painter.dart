import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/utils/app_icon_mapper.dart';
import '../../data/analytics_models.dart';

/// Paints a crisp donut ring for the Overview Spending Breakdown card.
class SpendingDonutPainter extends CustomPainter {
  const SpendingDonutPainter({required this.slices, required this.total});

  final List<SpendingSlice> slices;
  final int total;

  static const double _strokeWidth = 18;
  static const double _gapRadians = 0.05;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - _strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (total <= 0 || slices.isEmpty) {
      canvas.drawArc(
        rect,
        0,
        math.pi * 2,
        false,
        Paint()
          ..color = const Color(0xFFE2E8F0)
          ..style = PaintingStyle.stroke
          ..strokeWidth = _strokeWidth,
      );
      return;
    }

    var start = -math.pi / 2;
    final multi = slices.length > 1;
    for (final slice in slices) {
      final raw = (slice.amount / total) * math.pi * 2;
      final sweep = multi ? math.max(0.03, raw - _gapRadians) : raw;
      canvas.drawArc(
        rect,
        start + (multi ? _gapRadians / 2 : 0),
        sweep,
        false,
        Paint()
          ..color = AppIconMapper.parseColor(slice.colorHex)
          ..style = PaintingStyle.stroke
          ..strokeWidth = _strokeWidth
          ..strokeCap = multi ? StrokeCap.butt : StrokeCap.round,
      );
      start += raw;
    }
  }

  @override
  bool shouldRepaint(covariant SpendingDonutPainter oldDelegate) =>
      oldDelegate.slices != slices || oldDelegate.total != total;
}
