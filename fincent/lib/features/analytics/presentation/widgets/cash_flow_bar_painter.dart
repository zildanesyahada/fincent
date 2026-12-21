import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/analytics_models.dart';

/// Paints a 6-month grouped Income vs Expense bar chart with auto Y-axis.
class CashFlowBarPainter extends CustomPainter {
  const CashFlowBarPainter({required this.points});

  final List<CashFlowMonthPoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const leftPad = 42.0;
    const bottomPad = 24.0;
    const topPad = 8.0;
    final chartW = size.width - leftPad;
    final chartH = size.height - bottomPad - topPad;

    var maxVal = 0;
    for (final p in points) {
      maxVal = math.max(maxVal, math.max(p.income, p.expense));
    }
    final niceMax = _computeNiceMax(maxVal);

    final labelStyle = const TextStyle(
      fontSize: 10,
      color: AppColors.textTertiary,
      fontWeight: FontWeight.w500,
    );

    // Draw 3 horizontal gridlines (0, mid, max)
    final gridPaint = Paint()
      ..color = AppColors.borderSubtle
      ..strokeWidth = 1;

    for (var i = 0; i <= 2; i++) {
      final frac = i / 2;
      final y = topPad + chartH * (1 - frac);
      canvas.drawLine(Offset(leftPad, y), Offset(size.width, y), gridPaint);
      final axisVal = (niceMax * frac).round();
      final text = axisVal == 0
          ? '0'
          : CurrencyFormatter.formatCompactIdr(axisVal).replaceFirst('Rp ', '');
      _drawText(canvas, text, Offset(0, y - 6), labelStyle, width: leftPad - 6, align: TextAlign.right);
    }

    final slotW = chartW / points.length;
    final barW = math.min(12.0, slotW * 0.28);
    final barGap = 4.0;

    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      final cx = leftPad + slotW * i + slotW / 2;
      final incH = niceMax <= 0 ? 0.0 : (p.income / niceMax) * chartH;
      final expH = niceMax <= 0 ? 0.0 : (p.expense / niceMax) * chartH;

      final incRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(cx - barW - barGap / 2, topPad + chartH - incH, barW, incH),
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      );
      final expRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(cx + barGap / 2, topPad + chartH - expH, barW, expH),
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      );

      canvas.drawRRect(
        incRect,
        Paint()..color = p.isSelected ? AppColors.success : AppColors.success.withValues(alpha: 0.45),
      );
      canvas.drawRRect(
        expRect,
        Paint()..color = p.isSelected ? const Color(0xFFF43F5E) : const Color(0xFFF43F5E).withValues(alpha: 0.45),
      );

      final monthLabel = DateFormat('MMM', 'en_US').format(p.month);
      _drawText(
        canvas,
        monthLabel,
        Offset(cx - slotW / 2, topPad + chartH + 8),
        TextStyle(
          fontSize: 10,
          fontWeight: p.isSelected ? FontWeight.w700 : FontWeight.w500,
          color: p.isSelected ? AppColors.primary : AppColors.textSecondary,
        ),
        width: slotW,
        align: TextAlign.center,
      );
    }
  }

  int _computeNiceMax(int maxVal) {
    if (maxVal <= 0) return 1000000;
    if (maxVal <= 500000) return 500000;
    if (maxVal <= 1000000) return 1000000;
    final millions = (maxVal / 1000000).ceil();
    if (millions <= 2) return 2000000;
    if (millions <= 5) return 5000000;
    if (millions <= 10) return 10000000;
    return ((millions + 4) ~/ 5) * 5000000;
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset,
    TextStyle style, {
    required double width,
    required TextAlign align,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: align,
    )..layout(minWidth: width, maxWidth: width);
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CashFlowBarPainter oldDelegate) =>
      oldDelegate.points != points;
}
