import 'package:flutter/material.dart';

/// Paints the notched white bottom navigation bar background from FigCraft `702`.
class NotchedNavPainter extends CustomPainter {
  const NotchedNavPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = w / 2;

    const outerRadius = 20.0;
    const notchHalfWidth = 52.0;
    const notchDepth = 36.0;

    final path = Path()
      ..moveTo(0, outerRadius)
      ..quadraticBezierTo(0, 0, outerRadius, 0)
      ..lineTo(center - notchHalfWidth, 0)
      ..cubicTo(
        center - notchHalfWidth + 12,
        0,
        center - notchHalfWidth + 15,
        6,
        center - notchHalfWidth + 19,
        16,
      )
      ..cubicTo(
        center - 28,
        28,
        center - 16,
        notchDepth,
        center,
        notchDepth,
      )
      ..cubicTo(
        center + 16,
        notchDepth,
        center + 28,
        28,
        center + notchHalfWidth - 19,
        16,
      )
      ..cubicTo(
        center + notchHalfWidth - 15,
        6,
        center + notchHalfWidth - 12,
        0,
        center + notchHalfWidth,
        0,
      )
      ..lineTo(w - outerRadius, 0)
      ..quadraticBezierTo(w, 0, w, outerRadius)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    // Soft upward drop shadow matching FigCraft: offset (0, -4), blur 16, #0F172A 7%.
    final shadowPaint = Paint()
      ..color = const Color(0x120F172A)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.save();
    canvas.translate(0, -3);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
