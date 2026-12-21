import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Paints the tossing/bouncing emerald coin and assembles the Fincent F mark.
class FincentCoinLogoPainter extends CustomPainter {
  const FincentCoinLogoPainter({required this.progress});

  /// Normalized splash animation progress (`0.0` to `1.0`).
  final double progress;

  static const double _logoBox = 64.0;
  static const double _scale = _logoBox / 120.0;

  static const Color _topBarColor = Color(0xFF4F46E5);
  static const Color _stemColor = Color(0xFF1E1B4B);
  static const Color _coinColor = Color(0xFF10B981);

  double _interval(double start, double end, [Curve curve = Curves.linear]) {
    if (progress <= start) return 0.0;
    if (progress >= end) return 1.0;
    return curve.transform((progress - start) / (end - start));
  }

  Path _topBarPath() => Path()
    ..moveTo(26, 78)
    ..lineTo(26, 52)
    ..cubicTo(26, 32.118, 42.118, 16, 62, 16)
    ..lineTo(94, 16)
    ..cubicTo(97.314, 16, 100, 18.686, 100, 22)
    ..lineTo(100, 26)
    ..cubicTo(100, 34.837, 92.837, 42, 84, 42)
    ..lineTo(62, 42)
    ..cubicTo(55.373, 42, 50, 47.373, 50, 54)
    ..lineTo(50, 78)
    ..close();

  Path _stemPath() => Path()
    ..moveTo(26, 98)
    ..lineTo(26, 82)
    ..cubicTo(26, 62.118, 42.118, 46, 62, 46)
    ..lineTo(80, 46)
    ..cubicTo(83.314, 46, 86, 48.686, 86, 52)
    ..lineTo(86, 56)
    ..cubicTo(86, 64.837, 78.837, 72, 70, 72)
    ..lineTo(62, 72)
    ..cubicTo(55.373, 72, 50, 77.373, 50, 84)
    ..lineTo(50, 86)
    ..cubicTo(50, 94.837, 42.837, 102, 34, 102)
    ..lineTo(30, 102)
    ..cubicTo(27.791, 102, 26, 100.209, 26, 98)
    ..close();

  Offset _parabola(Offset a, Offset b, double lift, double t) {
    final x = a.dx + (b.dx - a.dx) * t;
    final y = a.dy + (b.dy - a.dy) * t - (4 * lift * t * (1 - t));
    return Offset(x, y);
  }

  void _drawScaledPart(Canvas canvas, Path path, Color color, double t, Offset pivot) {
    if (t <= 0.0) return;
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.scale(t, t);
    canvas.translate(-pivot.dx, -pivot.dy);
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final left = (size.width - _logoBox) / 2;
    final top = (size.height - _logoBox) / 2 + 6;
    canvas.save();
    canvas.translate(left, top);
    canvas.scale(_scale, _scale);

    final barT = _interval(0.25, 0.42, Curves.easeOutBack);
    final stemT = _interval(0.43, 0.58, Curves.easeOutBack);
    _drawScaledPart(canvas, _topBarPath(), _topBarColor, barT, const Offset(62, 42));
    _drawScaledPart(canvas, _stemPath(), _stemColor, stemT, const Offset(52, 74));

    const pStart = Offset(-18, 170);
    const pBounce1 = Offset(64, 24);
    const pBounce2 = Offset(44, 62);
    const pLand = Offset(74, 90);

    Offset pos = pLand;
    double scaleX = 1.0;
    double scaleY = 1.0;
    bool showRing = false;

    if (progress < 0.25) {
      final t = _interval(0.0, 0.25, Curves.easeOut);
      pos = _parabola(pStart, pBounce1, 130, t);
      scaleX = math.cos(t * math.pi * 3).abs().clamp(0.25, 1.0);
      showRing = true;
    } else if (progress < 0.43) {
      final t = _interval(0.25, 0.43, Curves.easeInOut);
      pos = _parabola(pBounce1, pBounce2, 46, t);
      scaleX = math.cos(t * math.pi * 2).abs().clamp(0.25, 1.0);
      showRing = true;
    } else if (progress < 0.58) {
      final t = _interval(0.43, 0.58, Curves.easeInOut);
      pos = _parabola(pBounce2, pLand, 34, t);
      scaleX = math.cos(t * math.pi * 1.5).abs().clamp(0.35, 1.0);
      showRing = true;
    } else if (progress < 0.65) {
      final t = _interval(0.58, 0.65);
      final wave = math.sin(t * math.pi * 2) * (1 - t);
      scaleX = 1.0 + wave * 0.28;
      scaleY = 1.0 - wave * 0.24;
    }

    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(scaleX, scaleY);
    canvas.drawCircle(Offset.zero, 12, Paint()..color = _coinColor);
    if (showRing) {
      canvas.drawCircle(
        Offset.zero,
        8.2,
        Paint()
          ..color = const Color(0x99FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant FincentCoinLogoPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
