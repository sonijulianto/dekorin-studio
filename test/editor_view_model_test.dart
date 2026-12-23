import 'package:dekorin_studio/domain/models/canvas_aspect_ratio.dart';
import 'package:dekorin_studio/domain/models/canvas_layer.dart';
import 'package:dekorin_studio/domain/models/carousel_project.dart';
import 'package:dekorin_studio/domain/models/carousel_template.dart';
import 'package:dekorin_studio/domain/models/studio_decor.dart';
import 'package:dekorin_studio/ui/features/editor/view_models/editor_view_model.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EditorViewModel', () {
    test('initializes with 4 portrait slides', () {
      final vm = EditorViewModel();

      expect(vm.project.slideCount, 4);
      expect(vm.project.aspectRatio, CanvasAspectRatio.portrait4x5);
      expect(vm.activeSlideIndex, 0);
      expect(vm.showSlideGuides, isTrue);
      expect(vm.layers, isEmpty);
    });

    test('adds and removes slides within valid bounds', () {
      final vm = EditorViewModel();

      vm.addSlide();
      expect(vm.project.slideCount, 5);
      expect(vm.activeSlideIndex, 4);

      while (vm.canAddSlide) {
        vm.addSlide();
      }
      expect(vm.project.slideCount, CarouselProject.maxSlides);
      vm.addSlide();
      expect(vm.project.slideCount, CarouselProject.maxSlides);

      while (vm.canRemoveSlide) {
        vm.removeSlide();
      }
      expect(vm.project.slideCount, CarouselProject.minSlides);
      expect(vm.activeSlideIndex, 0);
      vm.removeSlide();
      expect(vm.project.slideCount, CarouselProject.minSlides);
    });

    test('updates aspect ratio and canvas dimensions', () {
      final vm = EditorViewModel();

      vm.setAspectRatio(CanvasAspectRatio.square1x1);
      expect(vm.project.aspectRatio, CanvasAspectRatio.square1x1);
      expect(
        vm.project.totalCanvasWidth,
        CanvasAspectRatio.square1x1.canvasHeight * vm.project.slideCount,
      );

      vm.setAspectRatio(CanvasAspectRatio.story9x16);
      expect(vm.project.aspectRatio, CanvasAspectRatio.story9x16);
      expect(
        vm.project.aspectRatio.canvasWidth <
            CanvasAspectRatio.portrait4x5.canvasWidth,
        isTrue,
      );
    });

    test('updates title, background color, and guide toggle', () {
      final vm = EditorViewModel();

      vm.renameProject('  Promo Ramadan  ');
      expect(vm.project.title, 'Promo Ramadan');

      vm.renameProject('   ');
      expect(vm.project.title, 'Promo Ramadan');

      vm.setBackgroundColor(0xFF1A1B1E);
      expect(vm.project.backgroundColorValue, 0xFF1A1B1E);

      vm.toggleSlideGuides();
      expect(vm.showSlideGuides, isFalse);
    });

    test('clamps zoom scale between 0.25 and 3.0', () {
      final vm = EditorViewModel();

      vm.updateZoomScale(0.1);
      expect(vm.zoomScale, 0.25);

      vm.updateZoomScale(5.0);
      expect(vm.zoomScale, 3.0);

      vm.updateZoomScale(1.25);
      expect(vm.zoomScale, 1.25);
    });

    test('adds photo layer centered on active slide and transforms it', () {
      final vm = EditorViewModel();
      vm.setActiveSlide(1);

      final layer = vm.addPhotoLayer(
        imagePath: '/tmp/sample.jpg',
        imageAspectRatio: 2.0,
      );

      final slideWidth = vm.project.aspectRatio.canvasWidth;
      expect(vm.layers.length, 1);
      expect(vm.selectedLayerId, layer.id);
      expect(layer.x, closeTo(slideWidth * 1.5, 0.01));
      expect(layer.width / layer.height, closeTo(2.0, 0.01));

      vm.updateLayerTransform(
        layer.id,
        x: 350,
        y: 200,
        scale: 10.0,
        rotation: 0.5,
      );
      final updated = vm.selectedLayer!;
      expect(updated.x, 350);
      expect(updated.y, 200);
      expect(updated.scale, CanvasLayer.maxScale);
      expect(updated.rotation, 0.5);
    });

    test('reorders, duplicates, and removes layers', () {
      final vm = EditorViewModel();
      final a = vm.addPhotoLayer(imagePath: '/tmp/a.jpg');
      final b = vm.addPhotoLayer(imagePath: '/tmp/b.jpg');
      final c = vm.addPhotoLayer(imagePath: '/tmp/c.jpg');

      expect(vm.layers.map((l) => l.id).toList(), [a.id, b.id, c.id]);

      vm.sendLayerBackward(c.id);
      expect(vm.layers.map((l) => l.id).toList(), [a.id, c.id, b.id]);

      vm.bringLayerForward(a.id);
      expect(vm.layers.map((l) => l.id).toList(), [c.id, a.id, b.id]);

      vm.sendLayerToBack(b.id);
      expect(vm.layers.map((l) => l.id).toList(), [b.id, c.id, a.id]);

      vm.bringLayerToFront(b.id);
      expect(vm.layers.map((l) => l.id).toList(), [c.id, a.id, b.id]);

      vm.duplicateLayer(a.id);
      expect(vm.layers.length, 4);
      final copyId = vm.selectedLayerId!;
      expect(copyId, isNot(a.id));

      vm.removeLayer(copyId);
      expect(vm.layers.length, 3);
      expect(vm.selectedLayerId, isNull);
    });

    test('adds and styles text layer with automatic contrast', () {
      final vm = EditorViewModel();
      vm.setBackgroundColor(0xFF1A1B1E); // Dark background

      final textLayer = vm.addTextLayer(text: 'Halo Dekorin');
      expect(textLayer.isText, isTrue);
      expect(textLayer.textColorValue, 0xFFFFFFFF);

      vm.updateTextStyle(
        textLayer.id,
        text: 'Promo Baru',
        fontSize: 200.0, // Should clamp to maxFontSize
        isBold: false,
        isItalic: true,
        textAlign: TextAlign.left,
        textColorValue: 0xFFE6B87D,
      );

      final updated = vm.selectedLayer!;
      expect(updated.text, 'Promo Baru');
      expect(updated.fontSize, CanvasLayer.maxFontSize);
      expect(updated.isBold, isFalse);
      expect(updated.isItalic, isTrue);
      expect(updated.textAlign, TextAlign.left);
      expect(updated.textColorValue, 0xFFE6B87D);
    });

    test('applies preset carousel template', () {
      final vm = EditorViewModel();
      final template = CarouselTemplate.presets.firstWhere(
        (t) => t.id == 'bold-dark-promo',
      );

      vm.applyTemplate(template);

      expect(vm.project.slideCount, template.slideCount);
      expect(vm.project.aspectRatio, template.aspectRatio);
      expect(vm.project.backgroundColorValue, template.backgroundColorValue);
      expect(vm.layers.length, template.layers.length);
      expect(vm.activeSlideIndex, 0);
      expect(vm.selectedLayerId, isNull);
    });

    test('applies 2026 recap polaroid template with sample photos and replaces one', () {
      final vm = EditorViewModel();
      final template = CarouselTemplate.presets.firstWhere(
        (t) => t.id == 'recap-2026',
      );

      vm.applyTemplate(template);

      expect(vm.project.slideCount, 5);
      final photoSlots = vm.layers.where((l) => l.isPhoto).toList();
      expect(photoSlots.length, 19);
      expect(photoSlots.every((l) => l.isAssetImage), isTrue);

      final firstSlot = photoSlots.first;
      expect(firstSlot.hasFrame, isTrue);

      vm.setLayerImage(firstSlot.id, '/tmp/my_photo.jpg');
      final replaced = vm.selectedLayer!;
      expect(replaced.isAssetImage, isFalse);
      expect(replaced.imagePath, '/tmp/my_photo.jpg');
      expect(replaced.hasFrame, isTrue);
      expect(replaced.rotation, firstSlot.rotation);
    });

    test('supports undo and redo across edits and drag gestures', () {
      final vm = EditorViewModel();
      expect(vm.canUndo, isFalse);
      expect(vm.canRedo, isFalse);

      vm.renameProject('My Carousel');
      final text = vm.addTextLayer(text: 'Hello');
      expect(vm.canUndo, isTrue);
      expect(vm.layers.length, 1);

      // Simulate single drag gesture with multiple transform updates
      vm.setLayerInteracting(true);
      vm.updateLayerTransform(text.id, x: 100, y: 120);
      vm.updateLayerTransform(text.id, x: 250, y: 210);
      vm.setLayerInteracting(false);
      expect(vm.selectedLayer!.x, 250);

      // One undo reverts the whole drag gesture cleanly
      vm.undo();
      expect(vm.selectedLayer!.x, isNot(250));
      expect(vm.canRedo, isTrue);

      // Redo restores the dragged position
      vm.redo();
      expect(vm.selectedLayer!.x, 250);

      // Undo twice more removes text and restores title
      vm.undo();
      vm.undo();
      expect(vm.layers, isEmpty);
      vm.undo();
      expect(vm.project.title, 'Untitled Carousel');
      expect(vm.canUndo, isFalse);
    });

    test('snaps coordinates to slide center, seam, and vertical center', () {
      final vm = EditorViewModel();
      final slideWidth = vm.project.aspectRatio.canvasWidth;
      final centerY = vm.project.aspectRatio.canvasHeight / 2;

      // Near slide 1 center X and vertical center Y
      final snapCenter = vm.computeSnap(slideWidth / 2 + 4.0, centerY - 3.5);
      expect(snapCenter.x, slideWidth / 2);
      expect(snapCenter.y, centerY);
      expect(snapCenter.snapX, slideWidth / 2);
      expect(snapCenter.snapY, centerY);

      // Near slide 1->2 seam X
      final snapSeam = vm.computeSnap(slideWidth - 4.0, 100.0);
      expect(snapSeam.x, slideWidth);
      expect(snapSeam.snapX, slideWidth);
      expect(snapSeam.snapY, isNull);

      // Outside threshold does not snap
      final noSnap = vm.computeSnap(slideWidth * 0.25, 90.0);
      expect(noSnap.snapX, isNull);
      expect(noSnap.snapY, isNull);
    });

    test('adds sticker layers and updates photo filter, radius, and opacity', () {
      final vm = EditorViewModel();

      final tape = vm.addStickerLayer(StudioSticker.tapeGold);
      expect(tape.isSticker, isTrue);
      expect(tape.stickerKey, StudioSticker.tapeGold.keyName);

      final photo = vm.addPhotoLayer(imagePath: '/tmp/pic.jpg');
      vm.updateLayerStyle(
        photo.id,
        filterKey: StudioPhotoFilter.warm.keyName,
        cornerRadius: 18.0,
        opacity: 0.75,
      );

      final updated = vm.selectedLayer!;
      expect(updated.filterKey, 'warm');
      expect(updated.cornerRadius, 18.0);
      expect(updated.opacity, 0.75);

      // Verify JSON round-trip preserves new properties
      final restored = CanvasLayer.fromJson(updated.toJson());
      expect(restored.filterKey, 'warm');
      expect(restored.cornerRadius, 18.0);
      expect(restored.opacity, 0.75);
    });

    test('toggles layer lock and hidden states with undo support', () {
      final vm = EditorViewModel();
      final photo = vm.addPhotoLayer(imagePath: '/tmp/bg.jpg');
      expect(vm.selectedLayerId, photo.id);

      vm.toggleLayerLocked(photo.id);
      expect(vm.layers.first.isLocked, isTrue);
      expect(vm.selectedLayerId, isNull);

      vm.toggleLayerHidden(photo.id);
      expect(vm.layers.first.isHidden, isTrue);

      final restored = CanvasLayer.fromJson(vm.layers.first.toJson());
      expect(restored.isLocked, isTrue);
      expect(restored.isHidden, isTrue);

      vm.undo();
      expect(vm.layers.first.isHidden, isFalse);
      vm.undo();
      expect(vm.layers.first.isLocked, isFalse);
    });

    test('sets background gradient, frame color, and manages slides', () {
      final vm = EditorViewModel();
      final slideWidth = vm.project.aspectRatio.canvasWidth;

      vm.setBackgroundGradient(StudioBackgroundGradient.sunsetPeach.keyName);
      expect(
        vm.project.backgroundGradient,
        StudioBackgroundGradient.sunsetPeach,
      );

      final photo = vm.addPhotoLayer(imagePath: '/tmp/s1.jpg');
      vm.setLayerFrameColor(photo.id, 0xFFE6B87D);
      expect(vm.selectedLayer!.hasFrame, isTrue);
      expect(vm.selectedLayer!.frameColorValue, 0xFFE6B87D);

      // Duplicate slide 0 -> creates slide 1 with cloned layer shifted right
      vm.duplicateSlideAt(0);
      expect(vm.project.slideCount, 5);
      expect(vm.layers.length, 2);
      expect(vm.layers[1].x, closeTo(photo.x + slideWidth, 0.01));

      // Delete slide 0 -> shifts cloned layer back to slide 0
      vm.removeSlideAt(0);
      expect(vm.project.slideCount, 4);
      expect(vm.layers.length, 1);
      expect(vm.layers.first.x, closeTo(photo.x, 0.01));
    });

    test('applies template as empty placeholders and fills them sequentially', () {
      final vm = EditorViewModel();
      final template = CarouselTemplate.presets.firstWhere(
        (t) => t.id == 'coffee-diary',
      );

      vm.applyTemplate(template, emptyPhotoSlots: true);
      final placeholders = vm.layers.where((l) => l.isPlaceholder).toList();
      expect(placeholders.length, template.photoCount);

      vm.fillPlaceholders(['/tmp/1.jpg', '/tmp/2.jpg']);
      final remaining = vm.layers.where((l) => l.isPlaceholder).toList();
      expect(remaining.length, template.photoCount - 2);
      expect(
        vm.layers.where((l) => l.imagePath == '/tmp/1.jpg').length,
        1,
      );
      expect(
        vm.layers.where((l) => l.imagePath == '/tmp/2.jpg').length,
        1,
      );
    });

    test('resizes frame, applies aspect ratio preset, and adjusts frame padding', () {
      final vm = EditorViewModel();
      final photo = vm.addPhotoLayer(imagePath: '/tmp/resize.jpg');

      vm.resizeLayer(photo.id, width: 220, height: 180);
      expect(vm.selectedLayer!.width, 220);
      expect(vm.selectedLayer!.height, 180);

      vm.setLayerAspectRatio(photo.id, 16 / 9);
      expect(
        vm.selectedLayer!.width / vm.selectedLayer!.height,
        closeTo(16 / 9, 0.02),
      );

      vm.setLayerFramePadding(photo.id, 16.0);
      expect(vm.selectedLayer!.hasFrame, isTrue);
      expect(vm.selectedLayer!.framePadding, 16.0);
    });

    test('sets seamless background pattern and preserves it in JSON', () {
      final vm = EditorViewModel();
      final tartan = CarouselTemplate.presets.firstWhere(
        (t) => t.id == 'cozy-plaid-holidays',
      );

      vm.applyTemplate(tartan);
      expect(
        vm.project.backgroundPattern,
        StudioBackgroundPattern.tartanBurgundy,
      );

      final restored = CarouselProject.fromJson(vm.project.toJson());
      expect(
        restored.backgroundPattern,
        StudioBackgroundPattern.tartanBurgundy,
      );
    });
  });
}
