import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/carousel_project.dart';

/// Shared procedural painter rendering seamless patterned backgrounds across slides and HD export.
class BackgroundPatternPainter extends CustomPainter {
  const BackgroundPatternPainter({
    required this.pattern,
    this.scale = 1.0,
  });

  final StudioBackgroundPattern pattern;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    drawPattern(canvas, size, pattern, scale: scale);
  }

  static void drawPattern(
    Canvas canvas,
    Size size,
    StudioBackgroundPattern pattern, {
    double scale = 1.0,
  }) {
    if (pattern == StudioBackgroundPattern.none) return;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Color(pattern.baseColor),
    );

    switch (pattern) {
      case StudioBackgroundPattern.tartanBurgundy:
        _drawTartanBurgundy(canvas, size, scale);
      case StudioBackgroundPattern.ginghamSage:
        _drawGinghamSage(canvas, size, scale);
      case StudioBackgroundPattern.paperGrid:
        _drawPaperGrid(canvas, size, scale);
      case StudioBackgroundPattern.linenStripes:
        _drawLinenStripes(canvas, size, scale);
      case StudioBackgroundPattern.polkaBlush:
        _drawPolkaBlush(canvas, size, scale);
      case StudioBackgroundPattern.none:
        break;
    }
  }

  /// Rich wine-red tartan plaid with soft blush bands and delicate cream stitch lines.
  static void _drawTartanBurgundy(Canvas canvas, Size size, double s) {
    final unit = 64.0 * s;
    final bandPaint = Paint()..color = const Color(0x55D49B8C);
    final deepBandPaint = Paint()..color = const Color(0x5C2A0C12);
    final creamLinePaint = Paint()
      ..color = const Color(0xAAE9D5C4)
      ..strokeWidth = 1.2 * s;
    final fineStitchPaint = Paint()
      ..color = const Color(0x40FFFFFF)
      ..strokeWidth = 0.7 * s;

    // Vertical & horizontal wide tartan bands
    for (double x = 0; x < size.width; x += unit) {
      canvas.drawRect(Rect.fromLTWH(x, 0, unit * 0.24, size.height), bandPaint);
      canvas.drawRect(
        Rect.fromLTWH(x + unit * 0.50, 0, unit * 0.14, size.height),
        deepBandPaint,
      );
      canvas.drawLine(
        Offset(x + unit * 0.12, 0),
        Offset(x + unit * 0.12, size.height),
        creamLinePaint,
      );
      canvas.drawLine(
        Offset(x + unit * 0.57, 0),
        Offset(x + unit * 0.57, size.height),
        creamLinePaint,
      );
    }

    for (double y = 0; y < size.height; y += unit) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, unit * 0.24), bandPaint);
      canvas.drawRect(
        Rect.fromLTWH(0, y + unit * 0.50, size.width, unit * 0.14),
        deepBandPaint,
      );
      canvas.drawLine(
        Offset(0, y + unit * 0.12),
        Offset(size.width, y + unit * 0.12),
        creamLinePaint,
      );
      canvas.drawLine(
        Offset(0, y + unit * 0.57),
        Offset(size.width, y + unit * 0.57),
        creamLinePaint,
      );
    }

    // Subtle diagonal twill texture
    final twillStep = 10.0 * s;
    for (double x = -size.height; x < size.width; x += twillStep) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height * 0.35, 0),
        fineStitchPaint..color = const Color(0x0DFFFFFF),
      );
    }
  }

  static void _drawGinghamSage(Canvas canvas, Size size, double s) {
    final cell = 28.0 * s;
    final stripePaint = Paint()..color = const Color(0x408DA592);

    for (double x = 0; x < size.width; x += cell * 2) {
      canvas.drawRect(Rect.fromLTWH(x, 0, cell, size.height), stripePaint);
    }
    for (double y = 0; y < size.height; y += cell * 2) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, cell), stripePaint);
    }
  }

  static void _drawPaperGrid(Canvas canvas, Size size, double s) {
    final step = 22.0 * s;
    final linePaint = Paint()
      ..color = const Color(0x389A9082)
      ..strokeWidth = 0.8 * s;

    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  static void _drawLinenStripes(Canvas canvas, Size size, double s) {
    final step = 18.0 * s;
    final stripePaint = Paint()..color = const Color(0x30A6947A);

    for (double x = 0; x < size.width; x += step) {
      canvas.drawRect(Rect.fromLTWH(x, 0, step * 0.32, size.height), stripePaint);
    }
  }

  static void _drawPolkaBlush(Canvas canvas, Size size, double s) {
    final step = 26.0 * s;
    final dotPaint = Paint()..color = const Color(0x66D9AEB4);

    int row = 0;
    for (double y = step / 2; y < size.height; y += step) {
      final offsetX = row.isOdd ? step / 2 : 0.0;
      for (double x = offsetX; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 2.4 * s, dotPaint);
      }
      row++;
    }
  }

  @override
  bool shouldRepaint(covariant BackgroundPatternPainter oldDelegate) {
    return oldDelegate.pattern != pattern || oldDelegate.scale != scale;
  }
}
