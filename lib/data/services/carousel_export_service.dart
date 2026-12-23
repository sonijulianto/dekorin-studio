import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';

import '../../domain/models/canvas_layer.dart';
import '../../domain/models/carousel_project.dart';
import '../../domain/models/studio_decor.dart';
import '../../domain/models/studio_font.dart';
import '../../ui/features/editor/widgets/background_pattern_painter.dart';
import '../../ui/features/editor/widgets/sticker_painter.dart';

/// Progress callback reporting `(completed, total)`.
typedef ExportProgressCallback = void Function(int completed, int total);

/// Service that slices a seamless [CarouselProject] into HD per-slide PNGs and saves them to the gallery.
class CarouselExportService {
  /// Renders each slide of [project] into crisp PNG bytes at exact export resolution.
  Future<List<Uint8List>> renderSlides(
    CarouselProject project, {
    ExportProgressCallback? onProgress,
  }) async {
    final exportWidth = project.aspectRatio.exportWidth;
    final exportHeight = project.aspectRatio.exportHeight;
    final exportScale = exportWidth / project.aspectRatio.canvasWidth;

    final decodedImages = <String, ui.Image>{};
    final result = <Uint8List>[];

    try {
      // Decode each unique image path once for speed and memory safety.
      for (final layer in project.layers) {
        if (!layer.isPhoto ||
            layer.isPlaceholder ||
            decodedImages.containsKey(layer.imagePath)) {
          continue;
        }
        final image = await _decodeLayerImage(layer);
        if (image != null) {
          decodedImages[layer.imagePath] = image;
        }
      }

      for (int slideIndex = 0; slideIndex < project.slideCount; slideIndex++) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        final slideBounds = Rect.fromLTWH(
          0,
          0,
          exportWidth.toDouble(),
          exportHeight.toDouble(),
        );

        final fullBounds = Rect.fromLTWH(
          0,
          0,
          (exportWidth * project.slideCount).toDouble(),
          exportHeight.toDouble(),
        );
        final gradient = project.backgroundGradient;
        final pattern = project.backgroundPattern;

        canvas.clipRect(slideBounds);
        canvas.save();
        canvas.translate(-(slideIndex * exportWidth).toDouble(), 0);

        if (pattern != StudioBackgroundPattern.none) {
          BackgroundPatternPainter.drawPattern(
            canvas,
            fullBounds.size,
            pattern,
            scale: exportScale,
          );
        } else if (gradient != StudioBackgroundGradient.none) {
          canvas.drawRect(
            fullBounds,
            Paint()
              ..shader = ui.Gradient.linear(
                fullBounds.topLeft,
                fullBounds.bottomRight,
                [Color(gradient.startColor), Color(gradient.endColor)],
              ),
          );
        } else {
          canvas.drawRect(
            fullBounds,
            Paint()..color = Color(project.backgroundColorValue),
          );
        }

        for (final layer in project.layers) {
          if (layer.isHidden) continue;
          if (layer.isText) {
            _drawTextLayer(canvas, layer, exportScale);
            continue;
          }
          if (layer.isSticker) {
            _drawStickerLayer(canvas, layer, exportScale);
            continue;
          }
          if (layer.isPlaceholder) {
            _drawPlaceholderLayer(canvas, layer, exportScale);
            continue;
          }
          final image = decodedImages[layer.imagePath];
          if (image == null) continue;
          _drawLayer(canvas, layer, image, exportScale);
        }

        canvas.restore();

        final picture = recorder.endRecording();
        final rendered = await picture.toImage(exportWidth, exportHeight);
        picture.dispose();

        final byteData = await rendered.toByteData(
          format: ui.ImageByteFormat.png,
        );
        rendered.dispose();

        if (byteData != null) {
          result.add(byteData.buffer.asUint8List());
        }
        onProgress?.call(slideIndex + 1, project.slideCount);
      }

      return result;
    } finally {
      for (final image in decodedImages.values) {
        image.dispose();
      }
    }
  }

  /// Saves every rendered slide to the device gallery (requests permission automatically).
  Future<void> saveSlidesToGallery(
    CarouselProject project,
    List<Uint8List> slides, {
    ExportProgressCallback? onProgress,
  }) async {
    final safeTitle = _sanitizeFileName(project.title);
    for (int i = 0; i < slides.length; i++) {
      final fileName = '${safeTitle}_slide_${(i + 1).toString().padLeft(2, '0')}';
      await Gal.putImageBytes(
        slides[i],
        name: fileName,
        album: 'Dekorin Studio',
      );
      onProgress?.call(i + 1, slides.length);
    }
  }

  void _drawTextLayer(
    ui.Canvas canvas,
    CanvasLayer layer,
    double exportScale,
  ) {
    final centerX = layer.x * exportScale;
    final centerY = layer.y * exportScale;
    final drawWidth = layer.width * exportScale;
    final drawHeight = layer.height * exportScale;
    final padX = 10.0 * exportScale;
    final opacity = layer.opacity.clamp(0.0, 1.0);

    canvas.save();
    canvas.translate(centerX, centerY);
    canvas.rotate(layer.rotation);
    canvas.scale(layer.scale);

    if (layer.textBackgroundValue != null) {
      final bgColor = Color(layer.textBackgroundValue!).withValues(alpha: opacity);
      final bgRRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: drawWidth,
          height: drawHeight,
        ),
        Radius.circular(10.0 * exportScale),
      );
      canvas.drawRRect(bgRRect, Paint()..color = bgColor);
    }

    final textPainter = TextPainter(
      text: TextSpan(
        text: layer.text,
        style: StudioFont.fromKey(layer.fontFamily).resolveStyle(
          fontSize: layer.fontSize * exportScale,
          height: 1.15,
          isBold: layer.isBold,
          isItalic: layer.isItalic,
          color: Color(layer.textColorValue).withValues(alpha: opacity),
        ),
      ),
      textAlign: layer.textAlign,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: (drawWidth - padX * 2).clamp(1.0, double.infinity));

    final dx = switch (layer.textAlign) {
      TextAlign.left => -drawWidth / 2 + padX,
      TextAlign.right => drawWidth / 2 - padX - textPainter.width,
      _ => -textPainter.width / 2,
    };
    final dy = -textPainter.height / 2;
    textPainter.paint(canvas, Offset(dx, dy));

    canvas.restore();
  }

  void _drawStickerLayer(
    ui.Canvas canvas,
    CanvasLayer layer,
    double exportScale,
  ) {
    final centerX = layer.x * exportScale;
    final centerY = layer.y * exportScale;
    final drawWidth = layer.width * exportScale;
    final drawHeight = layer.height * exportScale;

    canvas.save();
    canvas.translate(centerX, centerY);
    canvas.rotate(layer.rotation);
    canvas.scale(layer.scale);
    canvas.translate(-drawWidth / 2, -drawHeight / 2);

    StickerPainter.drawSticker(
      canvas,
      Size(drawWidth, drawHeight),
      StudioSticker.fromKey(layer.stickerKey),
      opacity: layer.opacity,
    );

    canvas.restore();
  }

  void _drawPlaceholderLayer(
    ui.Canvas canvas,
    CanvasLayer layer,
    double exportScale,
  ) {
    final centerX = layer.x * exportScale;
    final centerY = layer.y * exportScale;
    final drawWidth = layer.width * exportScale;
    final drawHeight = layer.height * exportScale;
    final pad = layer.hasFrame ? layer.framePadding * exportScale : 0.0;
    final opacity = layer.opacity.clamp(0.0, 1.0);

    canvas.save();
    canvas.translate(centerX, centerY);
    canvas.rotate(layer.rotation);
    canvas.scale(layer.scale);

    final outerRect = Rect.fromCenter(
      center: Offset.zero,
      width: drawWidth,
      height: drawHeight,
    );

    if (layer.hasFrame) {
      _drawFrameAndShadow(canvas, outerRect, layer, exportScale, opacity);
    }

    final innerRect = outerRect.deflate(pad);
    canvas.drawRect(
      innerRect,
      Paint()..color = const Color(0xFFD5D4D8).withValues(alpha: opacity),
    );
    canvas.restore();
  }

  void _drawFrameAndShadow(
    ui.Canvas canvas,
    Rect outerRect,
    CanvasLayer layer,
    double exportScale,
    double opacity,
  ) {
    // Subtle drop shadow matching Polaroid scrapbook look.
    final shadowRect = outerRect.shift(Offset(0, 4 * exportScale));
    canvas.drawRect(
      shadowRect,
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, 0.16 * opacity)
        ..maskFilter = ui.MaskFilter.blur(
          ui.BlurStyle.normal,
          5 * exportScale,
        ),
    );
    canvas.drawRect(
      outerRect,
      Paint()..color = Color(layer.frameColorValue).withValues(alpha: opacity),
    );
  }

  void _drawLayer(
    ui.Canvas canvas,
    CanvasLayer layer,
    ui.Image image,
    double exportScale,
  ) {
    final centerX = layer.x * exportScale;
    final centerY = layer.y * exportScale;
    final drawWidth = layer.width * exportScale;
    final drawHeight = layer.height * exportScale;
    final pad = layer.hasFrame ? layer.framePadding * exportScale : 0.0;
    final opacity = layer.opacity.clamp(0.0, 1.0);

    final outerRect = Rect.fromCenter(
      center: Offset.zero,
      width: drawWidth,
      height: drawHeight,
    );
    final dstRect = outerRect.deflate(pad);

    final srcRect = _coverSourceRect(
      imageSize: Size(image.width.toDouble(), image.height.toDouble()),
      targetSize: dstRect.size,
    );

    final filter = StudioPhotoFilter.fromKey(layer.filterKey).colorFilter;
    final paint = Paint()
      ..isAntiAlias = true
      ..filterQuality = FilterQuality.high
      ..colorFilter = filter
      ..color = Color.fromRGBO(255, 255, 255, opacity);

    canvas.save();
    canvas.translate(centerX, centerY);
    canvas.rotate(layer.rotation);
    canvas.scale(layer.scale);
    if (layer.hasFrame) {
      _drawFrameAndShadow(canvas, outerRect, layer, exportScale, opacity);
    }
    if (layer.cornerRadius > 0) {
      final r = layer.cornerRadius * exportScale;
      canvas.clipRRect(RRect.fromRectAndRadius(dstRect, Radius.circular(r)));
    }
    canvas.drawImageRect(image, srcRect, dstRect, paint);
    canvas.restore();
  }

  /// Computes the source crop rectangle replicating `BoxFit.cover`.
  Rect _coverSourceRect({
    required Size imageSize,
    required Size targetSize,
  }) {
    final imageRatio = imageSize.width / imageSize.height;
    final targetRatio = targetSize.width / targetSize.height;

    if (imageRatio > targetRatio) {
      final croppedWidth = imageSize.height * targetRatio;
      final left = (imageSize.width - croppedWidth) / 2;
      return Rect.fromLTWH(left, 0, croppedWidth, imageSize.height);
    } else {
      final croppedHeight = imageSize.width / targetRatio;
      final top = (imageSize.height - croppedHeight) / 2;
      return Rect.fromLTWH(0, top, imageSize.width, croppedHeight);
    }
  }

  Future<ui.Image?> _decodeLayerImage(CanvasLayer layer) async {
    try {
      final Uint8List bytes;
      if (layer.isAssetImage) {
        final data = await rootBundle.load(layer.assetPath);
        bytes = data.buffer.asUint8List();
      } else {
        final file = File(layer.imagePath);
        if (!await file.exists()) return null;
        bytes = await file.readAsBytes();
      }
      final completer = Completer<ui.Image>();
      ui.decodeImageFromList(bytes, completer.complete);
      return await completer.future;
    } catch (_) {
      return null;
    }
  }

  String _sanitizeFileName(String title) {
    final cleaned = title
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return cleaned.isEmpty ? 'dekorin_carousel' : cleaned;
  }
}
