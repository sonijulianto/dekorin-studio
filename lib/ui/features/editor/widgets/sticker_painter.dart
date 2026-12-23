import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/studio_decor.dart';

/// Shared pure-vector painter for scrapbook stickers and washi tapes.
/// Used both on the live editor canvas and during HD `PictureRecorder` export.
class StickerPainter extends CustomPainter {
  const StickerPainter({required this.sticker, this.opacity = 1.0});

  final StudioSticker sticker;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    drawSticker(canvas, size, sticker, opacity: opacity);
  }

  static void drawSticker(
    Canvas canvas,
    Size size,
    StudioSticker sticker, {
    double opacity = 1.0,
  }) {
    final safeOpacity = opacity.clamp(0.0, 1.0);
    final baseColor = Color(sticker.colorValue).withValues(alpha: safeOpacity);

    if (sticker.isTape) {
      _drawWashiTape(canvas, size, baseColor, safeOpacity);
      return;
    }

    switch (sticker) {
      case StudioSticker.sparkle:
        _drawSparkle(canvas, size, baseColor);
      case StudioSticker.heart:
        _drawHeart(canvas, size, baseColor);
      case StudioSticker.sunburst:
        _drawSunburst(canvas, size, baseColor);
      case StudioSticker.arrowRight:
        _drawArrow(canvas, size, baseColor);
      case StudioSticker.stamp2026:
        _drawStamp2026(canvas, size, baseColor);
      default:
        _drawWashiTape(canvas, size, baseColor, safeOpacity);
    }
  }

  static void _drawWashiTape(
    Canvas canvas,
    Size size,
    Color color,
    double opacity,
  ) {
    final path = Path();
    final toothDepth = size.width * 0.035;
    const teeth = 6;
    final stepY = size.height / teeth;

    // Slight jagged torn paper edges on left and right.
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    for (int i = 0; i < teeth; i++) {
      final yMid = stepY * (i + 0.5);
      final yEnd = stepY * (i + 1);
      path.lineTo(size.width - (i.isEven ? toothDepth : 0), yMid);
      path.lineTo(size.width, yEnd);
    }
    path.lineTo(0, size.height);
    for (int i = teeth; i > 0; i--) {
      final yMid = stepY * (i - 0.5);
      final yEnd = stepY * (i - 1);
      path.lineTo(i.isEven ? toothDepth : 0, yMid);
      path.lineTo(0, yEnd);
    }
    path.close();

    // Soft translucent shadow
    canvas.save();
    canvas.translate(0, 1.5);
    canvas.drawPath(
      path,
      Paint()..color = Color.fromRGBO(0, 0, 0, 0.14 * opacity),
    );
    canvas.restore();

    // Translucent paper fill
    canvas.drawPath(
      path,
      Paint()..color = color.withValues(alpha: opacity * 0.88),
    );

    // Subtle diagonal paper stripes
    final stripePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14 * opacity)
      ..strokeWidth = 2.0;
    canvas.save();
    canvas.clipPath(path);
    for (double x = -size.height; x < size.width + size.height; x += 14) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height * 0.6, 0),
        stripePaint,
      );
    }
    canvas.restore();
  }

  static void _drawSparkle(Canvas canvas, Size size, Color color) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rx = size.width * 0.46;
    final ry = size.height * 0.46;
    final inner = size.width * 0.12;

    final path = Path()
      ..moveTo(cx, cy - ry)
      ..quadraticBezierTo(cx + inner * 0.4, cy - inner * 0.4, cx + rx, cy)
      ..quadraticBezierTo(cx + inner * 0.4, cy + inner * 0.4, cx, cy + ry)
      ..quadraticBezierTo(cx - inner * 0.4, cy + inner * 0.4, cx - rx, cy)
      ..quadraticBezierTo(cx - inner * 0.4, cy - inner * 0.4, cx, cy - ry)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  static void _drawHeart(Canvas canvas, Size size, Color color) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.5, h * 0.88)
      ..cubicTo(w * 0.08, h * 0.58, w * 0.04, h * 0.18, w * 0.28, h * 0.14)
      ..cubicTo(w * 0.42, h * 0.12, w * 0.48, h * 0.24, w * 0.5, h * 0.30)
      ..cubicTo(w * 0.52, h * 0.24, w * 0.58, h * 0.12, w * 0.72, h * 0.14)
      ..cubicTo(w * 0.96, h * 0.18, w * 0.92, h * 0.58, w * 0.5, h * 0.88)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  static void _drawSunburst(Canvas canvas, Size size, Color color) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outer = math.min(cx, cy) * 0.94;
    final inner = outer * 0.52;
    const points = 12;

    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = (math.pi * i) / points - math.pi / 2;
      final x = cx + math.cos(angle) * radius;
      final y = cy + math.sin(angle) * radius;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  static void _drawArrow(Canvas canvas, Size size, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height * 0.10
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.08, size.height * 0.58)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.20,
        size.width * 0.88,
        size.height * 0.52,
      );
    canvas.drawPath(path, paint);

    final head = Path()
      ..moveTo(size.width * 0.72, size.height * 0.28)
      ..lineTo(size.width * 0.89, size.height * 0.52)
      ..lineTo(size.width * 0.68, size.height * 0.72);
    canvas.drawPath(head, paint);
  }

  static void _drawStamp2026(Canvas canvas, Size size, Color color) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.46;

    final outerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04;
    final innerPaint = Paint()
      ..color = color.withValues(alpha: color.a * 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.015;

    canvas.drawCircle(center, radius, outerPaint);
    canvas.drawCircle(center, radius * 0.80, innerPaint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: '2026\nRECAP',
        style: TextStyle(
          color: color,
          fontSize: size.width * 0.19,
          height: 1.05,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant StickerPainter oldDelegate) {
    return oldDelegate.sticker != sticker || oldDelegate.opacity != opacity;
  }
}
