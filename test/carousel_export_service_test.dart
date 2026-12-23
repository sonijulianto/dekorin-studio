import 'dart:async';
import 'dart:ui' as ui;

import 'package:dekorin_studio/data/services/carousel_export_service.dart';
import 'package:dekorin_studio/domain/models/canvas_aspect_ratio.dart';
import 'package:dekorin_studio/domain/models/carousel_project.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CarouselExportService slices slides at exact HD dimensions', () async {
    final service = CarouselExportService();
    const project = CarouselProject(
      id: 'export-test',
      title: 'Test Export',
      aspectRatio: CanvasAspectRatio.square1x1,
      slideCount: 3,
      backgroundColorValue: 0xFF1A1B1E,
    );

    final progressEvents = <int>[];
    final slides = await service.renderSlides(
      project,
      onProgress: (done, total) => progressEvents.add(done),
    );

    expect(slides.length, 3);
    expect(progressEvents, [1, 2, 3]);

    final completer = Completer<ui.Image>();
    ui.decodeImageFromList(slides.first, completer.complete);
    final decoded = await completer.future;
    expect(decoded.width, 1080);
    expect(decoded.height, 1080);
    decoded.dispose();
  });
}
