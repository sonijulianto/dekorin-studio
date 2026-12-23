import 'dart:io';

import 'package:dekorin_studio/data/repositories/project_repository.dart';
import 'package:dekorin_studio/data/services/project_storage_service.dart';
import 'package:dekorin_studio/domain/models/canvas_aspect_ratio.dart';
import 'package:dekorin_studio/domain/models/canvas_layer.dart';
import 'package:dekorin_studio/domain/models/carousel_project.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;
  late File storageFile;
  late ProjectRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('dekorin_drafts_test_');
    storageFile = File('${tempDir.path}/dekorin_drafts.json');
    repository = ProjectRepository(
      storageService: ProjectStorageService(
        fileProvider: () async => storageFile,
      ),
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('saves and loads project drafts with photo and text layers', () async {
    const project = CarouselProject(
      id: 'p-1',
      title: 'Promo Akhir Tahun',
      aspectRatio: CanvasAspectRatio.square1x1,
      slideCount: 5,
      backgroundColorValue: 0xFF1A1B1E,
      layers: [
        CanvasLayer(
          id: 'layer-1',
          type: CanvasLayerType.photo,
          label: 'Foto 1',
          imagePath: '/tmp/photo.jpg',
          x: 210,
          y: 210,
          width: 300,
          height: 200,
          scale: 1.5,
          rotation: 0.25,
        ),
        CanvasLayer(
          id: 'layer-2',
          type: CanvasLayerType.text,
          label: 'Teks 2',
          text: 'DISKON 50%',
          fontSize: 40,
          textColorValue: 0xFFE6B87D,
          isBold: true,
          isItalic: true,
          textAlign: TextAlign.left,
          textBackgroundValue: 0xFF000000,
          x: 420,
          y: 120,
          width: 280,
          height: 90,
        ),
      ],
    );

    await repository.saveDraft(project);
    final loaded = await repository.loadDrafts();

    expect(loaded.length, 1);
    final restored = loaded.first;
    expect(restored.id, 'p-1');
    expect(restored.title, 'Promo Akhir Tahun');
    expect(restored.aspectRatio, CanvasAspectRatio.square1x1);
    expect(restored.slideCount, 5);
    expect(restored.backgroundColorValue, 0xFF1A1B1E);
    expect(restored.layers.length, 2);

    final photo = restored.layers[0];
    expect(photo.isPhoto, isTrue);
    expect(photo.imagePath, '/tmp/photo.jpg');
    expect(photo.scale, 1.5);
    expect(photo.rotation, 0.25);

    final text = restored.layers[1];
    expect(text.isText, isTrue);
    expect(text.text, 'DISKON 50%');
    expect(text.fontSize, 40);
    expect(text.isItalic, isTrue);
    expect(text.textAlign, TextAlign.left);
    expect(text.textBackgroundValue, 0xFF000000);
  });

  test('orders newest updated draft first and deletes drafts', () async {
    const first = CarouselProject(
      id: 'd-1',
      title: 'Draft 1',
      aspectRatio: CanvasAspectRatio.portrait4x5,
      slideCount: 4,
      backgroundColorValue: 0xFFF7F4EF,
    );
    const second = CarouselProject(
      id: 'd-2',
      title: 'Draft 2',
      aspectRatio: CanvasAspectRatio.story9x16,
      slideCount: 3,
      backgroundColorValue: 0xFF1F2B3D,
    );

    await repository.saveDraft(first);
    await repository.saveDraft(second);
    var drafts = await repository.loadDrafts();
    expect(drafts.map((d) => d.id).toList(), ['d-2', 'd-1']);

    await repository.saveDraft(first.copyWith(title: 'Draft 1 Updated'));
    drafts = await repository.loadDrafts();
    expect(drafts.map((d) => d.id).toList(), ['d-1', 'd-2']);
    expect(drafts.first.title, 'Draft 1 Updated');

    await repository.deleteDraft('d-1');
    drafts = await repository.loadDrafts();
    expect(drafts.map((d) => d.id).toList(), ['d-2']);
  });

  test('recovers gracefully from corrupted storage file', () async {
    await storageFile.writeAsString('{not valid json');
    final drafts = await repository.loadDrafts();
    expect(drafts, isEmpty);
  });
}
