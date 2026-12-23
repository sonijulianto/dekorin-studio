import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../../../../data/repositories/project_repository.dart';
import '../../../../domain/models/canvas_aspect_ratio.dart';
import '../../../../domain/models/canvas_layer.dart';
import '../../../../domain/models/carousel_project.dart';
import '../../../../domain/models/carousel_template.dart';
import '../../../../domain/models/studio_decor.dart';

/// ViewModel managing the active Dekorin Studio seamless canvas, layer state, and drafts.
class EditorViewModel extends ChangeNotifier {
  EditorViewModel({
    CarouselProject? initialProject,
    this._projectRepository,
  }) : _project =
           initialProject ??
           const CarouselProject(
             id: 'draft-1',
             title: 'Untitled Carousel',
             aspectRatio: CanvasAspectRatio.portrait4x5,
             slideCount: 4,
             backgroundColorValue: 0xFFF7F4EF,
           );

  final ProjectRepository? _projectRepository;

  /// Curated studio background swatches (ARGB ints).
  static const List<int> backgroundSwatches = [
    0xFFFFFFFF, // Pure White
    0xFFF7F4EF, // Warm Paper
    0xFFEBE4D8, // Sand Cream
    0xFFDFE6E2, // Sage Mist
    0xFFE5ECF4, // Sky Tint
    0xFFF2E2E4, // Dusty Rose
    0xFF31353B, // Slate Gray
    0xFF1A1B1E, // Charcoal
    0xFF000000, // Matte Black
    0xFF1F2B3D, // Midnight Navy
    0xFFB86B4B, // Terracotta
    0xFF3F5447, // Deep Forest
  ];

  /// Curated text color swatches.
  static const List<int> textColorSwatches = [
    0xFF1A1B1E, // Charcoal
    0xFFFFFFFF, // White
    0xFFE6B87D, // Studio Gold
    0xFFB86B4B, // Terracotta
    0xFF3F5447, // Deep Forest
    0xFF1F2B3D, // Midnight Navy
    0xFFE57373, // Soft Coral
    0xFF9A9CA6, // Cool Gray
  ];

  /// Curated Polaroid frame border color swatches.
  static const List<int> frameColorSwatches = [
    0xFFFCFBF7, // Pure Polaroid White
    0xFFF2ECE1, // Warm Cream
    0xFFE5DAC8, // Sand Kraft
    0xFF23242A, // Matte Charcoal
    0xFFE6B87D, // Studio Gold
    0xFFEED8DC, // Soft Blush
  ];

  CarouselProject _project;
  CarouselProject get project => _project;

  int _activeSlideIndex = 0;
  int get activeSlideIndex => _activeSlideIndex;

  bool _showSlideGuides = true;
  bool get showSlideGuides => _showSlideGuides;

  double _zoomScale = 1.0;
  double get zoomScale => _zoomScale;

  String? _selectedLayerId;
  String? get selectedLayerId => _selectedLayerId;

  bool _isLayerInteracting = false;
  bool get isLayerInteracting => _isLayerInteracting;

  int _nextLayerNumber = 1;

  List<CarouselProject> _drafts = const [];
  List<CarouselProject> get drafts => _drafts;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  bool _hasSavedDraft = false;
  bool get hasSavedDraft => _hasSavedDraft;

  // --- Undo / Redo history ---
  static const int _maxHistory = 30;
  final List<CarouselProject> _undoStack = [];
  final List<CarouselProject> _redoStack = [];
  bool _gestureSnapshotRecorded = false;

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  // --- Active magnetic snap guides (in canvas logical coordinates) ---
  static const double snapThreshold = 6.0;
  double? _activeSnapX;
  double? get activeSnapX => _activeSnapX;

  double? _activeSnapY;
  double? get activeSnapY => _activeSnapY;

  void _pushUndoSnapshot() {
    _undoStack.add(_project);
    if (_undoStack.length > _maxHistory) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  void undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(_project);
    _project = _undoStack.removeLast();
    _clampUiAfterHistoryChange();
    notifyListeners();
  }

  void redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(_project);
    _project = _redoStack.removeLast();
    _clampUiAfterHistoryChange();
    notifyListeners();
  }

  void _clampUiAfterHistoryChange() {
    if (_activeSlideIndex >= _project.slideCount) {
      _activeSlideIndex = _project.slideCount - 1;
    }
    if (_selectedLayerId != null &&
        !_project.layers.any((l) => l.id == _selectedLayerId)) {
      _selectedLayerId = null;
    }
    _activeSnapX = null;
    _activeSnapY = null;
  }

  /// Captures one undo snapshot at the start of a continuous drag/scale/rotate gesture.
  void beginLayerGesture() {
    if (_gestureSnapshotRecorded) return;
    _pushUndoSnapshot();
    _gestureSnapshotRecorded = true;
  }

  /// Clears active snap guides and resets gesture snapshot flag when drag ends.
  void endLayerGesture() {
    _gestureSnapshotRecorded = false;
    if (_activeSnapX != null || _activeSnapY != null) {
      _activeSnapX = null;
      _activeSnapY = null;
      notifyListeners();
    }
  }

  /// Snaps candidate `(x, y)` center coordinates to slide centers, slide seams, or canvas vertical center.
  ({double x, double y, double? snapX, double? snapY}) computeSnap(
    double x,
    double y,
  ) {
    final slideWidth = _project.aspectRatio.canvasWidth;
    final centerY = _project.aspectRatio.canvasHeight / 2;

    double? bestSnapX;
    double bestDistX = snapThreshold + 0.01;
    for (int i = 0; i <= _project.slideCount; i++) {
      final seamX = slideWidth * i;
      final dSeam = (x - seamX).abs();
      if (dSeam < bestDistX) {
        bestDistX = dSeam;
        bestSnapX = seamX;
      }
      if (i < _project.slideCount) {
        final midX = slideWidth * i + slideWidth / 2;
        final dMid = (x - midX).abs();
        if (dMid < bestDistX) {
          bestDistX = dMid;
          bestSnapX = midX;
        }
      }
    }

    double? bestSnapY;
    if ((y - centerY).abs() <= snapThreshold) {
      bestSnapY = centerY;
    }

    return (
      x: bestSnapX ?? x,
      y: bestSnapY ?? y,
      snapX: bestSnapX,
      snapY: bestSnapY,
    );
  }

  List<CanvasLayer> get layers => _project.layers;

  CanvasLayer? get selectedLayer {
    final id = _selectedLayerId;
    if (id == null) return null;
    for (final layer in _project.layers) {
      if (layer.id == id) return layer;
    }
    return null;
  }

  int get selectedLayerIndex {
    final id = _selectedLayerId;
    if (id == null) return -1;
    return _project.layers.indexWhere((layer) => layer.id == id);
  }

  bool get canAddSlide => _project.slideCount < CarouselProject.maxSlides;
  bool get canRemoveSlide => _project.slideCount > CarouselProject.minSlides;

  void renameProject(String newTitle) {
    final trimmed = newTitle.trim();
    if (trimmed.isEmpty || trimmed == _project.title) return;
    _pushUndoSnapshot();
    _project = _project.copyWith(title: trimmed);
    notifyListeners();
  }

  void setAspectRatio(CanvasAspectRatio ratio) {
    if (_project.aspectRatio == ratio) return;
    _pushUndoSnapshot();
    _project = _project.copyWith(aspectRatio: ratio);
    notifyListeners();
  }

  void addSlide() {
    if (!canAddSlide) return;
    _pushUndoSnapshot();
    final nextCount = _project.slideCount + 1;
    _project = _project.copyWith(slideCount: nextCount);
    _activeSlideIndex = nextCount - 1;
    notifyListeners();
  }

  void removeSlide() {
    if (!canRemoveSlide) return;
    _pushUndoSnapshot();
    final nextCount = _project.slideCount - 1;
    _project = _project.copyWith(slideCount: nextCount);
    if (_activeSlideIndex >= nextCount) {
      _activeSlideIndex = nextCount - 1;
    }
    notifyListeners();
  }

  void setActiveSlide(int index) {
    final clamped = index.clamp(0, _project.slideCount - 1);
    if (_activeSlideIndex == clamped) return;
    _activeSlideIndex = clamped;
    notifyListeners();
  }

  void setBackgroundColor(int colorValue) {
    if (_project.backgroundColorValue == colorValue &&
        _project.backgroundGradientKey == 'none' &&
        _project.backgroundPatternKey == 'none') {
      return;
    }
    _pushUndoSnapshot();
    _project = _project.copyWith(
      backgroundColorValue: colorValue,
      backgroundGradientKey: 'none',
      backgroundPatternKey: 'none',
    );
    notifyListeners();
  }

  void setBackgroundGradient(String gradientKey) {
    if (_project.backgroundGradientKey == gradientKey &&
        _project.backgroundPatternKey == 'none') {
      return;
    }
    _pushUndoSnapshot();
    final preset = StudioBackgroundGradient.fromKey(gradientKey);
    _project = _project.copyWith(
      backgroundGradientKey: gradientKey,
      backgroundPatternKey: 'none',
      backgroundColorValue: preset == StudioBackgroundGradient.none
          ? _project.backgroundColorValue
          : preset.startColor,
    );
    notifyListeners();
  }

  void setBackgroundPattern(String patternKey) {
    if (_project.backgroundPatternKey == patternKey) return;
    _pushUndoSnapshot();
    final preset = StudioBackgroundPattern.fromKey(patternKey);
    _project = _project.copyWith(
      backgroundPatternKey: patternKey,
      backgroundGradientKey: 'none',
      backgroundColorValue: preset == StudioBackgroundPattern.none
          ? _project.backgroundColorValue
          : preset.baseColor,
    );
    notifyListeners();
  }

  void setLayerFrameColor(String id, int colorValue) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    final current = _project.layers[index];
    if (!current.isPhoto) return;

    _pushUndoSnapshot();
    final updated = List<CanvasLayer>.from(_project.layers);
    updated[index] = current.copyWith(
      hasFrame: true,
      frameColorValue: colorValue,
    );
    _project = _project.copyWith(layers: updated);
    notifyListeners();
  }

  /// Duplicates a specific slide and clones all layers centered inside it.
  void duplicateSlideAt(int slideIndex) {
    if (!canAddSlide) return;
    if (slideIndex < 0 || slideIndex >= _project.slideCount) return;

    _pushUndoSnapshot();
    final slideWidth = _project.aspectRatio.canvasWidth;
    final insertAfterX = slideWidth * (slideIndex + 1);
    final slideStartX = slideWidth * slideIndex;

    final updatedLayers = <CanvasLayer>[];
    final clones = <CanvasLayer>[];

    for (final layer in _project.layers) {
      if (layer.x >= insertAfterX) {
        updatedLayers.add(layer.copyWith(x: layer.x + slideWidth));
      } else {
        updatedLayers.add(layer);
        if (layer.x >= slideStartX && layer.x < insertAfterX) {
          final num = _nextLayerNumber++;
          clones.add(
            layer.copyWith(
              id: 'layer-$num',
              x: layer.x + slideWidth,
            ),
          );
        }
      }
    }

    _project = _project.copyWith(
      slideCount: _project.slideCount + 1,
      layers: [...updatedLayers, ...clones],
    );
    _activeSlideIndex = slideIndex + 1;
    notifyListeners();
  }

  /// Removes a specific slide and shifts subsequent slides' layers left.
  void removeSlideAt(int slideIndex) {
    if (!canRemoveSlide) return;
    if (slideIndex < 0 || slideIndex >= _project.slideCount) return;

    _pushUndoSnapshot();
    final slideWidth = _project.aspectRatio.canvasWidth;
    final startX = slideWidth * slideIndex;
    final endX = slideWidth * (slideIndex + 1);

    final updatedLayers = <CanvasLayer>[];
    for (final layer in _project.layers) {
      if (layer.x >= startX && layer.x < endX) {
        continue; // Drop layers centered in the deleted slide
      }
      if (layer.x >= endX) {
        updatedLayers.add(layer.copyWith(x: layer.x - slideWidth));
      } else {
        updatedLayers.add(layer);
      }
    }

    final nextCount = _project.slideCount - 1;
    _project = _project.copyWith(slideCount: nextCount, layers: updatedLayers);
    if (_activeSlideIndex >= nextCount) {
      _activeSlideIndex = nextCount - 1;
    }
    if (_selectedLayerId != null &&
        !updatedLayers.any((l) => l.id == _selectedLayerId)) {
      _selectedLayerId = null;
    }
    notifyListeners();
  }

  void toggleSlideGuides() {
    _showSlideGuides = !_showSlideGuides;
    notifyListeners();
  }

  void updateZoomScale(double scale) {
    final clamped = scale.clamp(0.25, 3.0);
    if ((_zoomScale - clamped).abs() < 0.01) return;
    _zoomScale = clamped;
    notifyListeners();
  }

  // --- Layer management ---

  void setLayerInteracting(bool active) {
    if (_isLayerInteracting == active) return;
    _isLayerInteracting = active;
    if (active) {
      beginLayerGesture();
    } else {
      endLayerGesture();
    }
    notifyListeners();
  }

  void selectLayer(String? id) {
    if (_selectedLayerId == id) return;
    _selectedLayerId = id;
    notifyListeners();
  }

  /// Adds a new photo layer centered on the currently active slide.
  CanvasLayer addPhotoLayer({
    required String imagePath,
    double imageAspectRatio = 1.0,
  }) {
    final safeRatio = imageAspectRatio.isFinite && imageAspectRatio > 0
        ? imageAspectRatio.clamp(0.25, 4.0)
        : 1.0;

    final maxSide = _project.aspectRatio.canvasWidth * 0.78;
    final double width;
    final double height;
    if (safeRatio >= 1.0) {
      width = maxSide;
      height = maxSide / safeRatio;
    } else {
      height = maxSide;
      width = maxSide * safeRatio;
    }

    final slideWidth = _project.aspectRatio.canvasWidth;
    final centerX = slideWidth * _activeSlideIndex + slideWidth / 2;
    final centerY = _project.aspectRatio.canvasHeight / 2;

    final layerNumber = _nextLayerNumber++;
    final layer = CanvasLayer(
      id: 'layer-$layerNumber',
      imagePath: imagePath,
      label: 'Foto $layerNumber',
      x: centerX,
      y: centerY,
      width: width,
      height: height,
    );

    _pushUndoSnapshot();
    _project = _project.copyWith(layers: [..._project.layers, layer]);
    _selectedLayerId = layer.id;
    notifyListeners();
    return layer;
  }

  /// Adds a new text layer centered on the currently active slide.
  CanvasLayer addTextLayer({String text = 'Tulis judul\ndi sini'}) {
    final slideWidth = _project.aspectRatio.canvasWidth;
    final centerX = slideWidth * _activeSlideIndex + slideWidth / 2;
    final centerY = _project.aspectRatio.canvasHeight / 2;

    final isLightBg =
        Color(_project.backgroundColorValue).computeLuminance() > 0.5;
    final defaultTextColor = isLightBg ? 0xFF1A1B1E : 0xFFFFFFFF;

    final layerNumber = _nextLayerNumber++;
    final layer = CanvasLayer(
      id: 'layer-$layerNumber',
      type: CanvasLayerType.text,
      label: 'Teks $layerNumber',
      text: text,
      fontSize: 32.0,
      textColorValue: defaultTextColor,
      isBold: true,
      textAlign: TextAlign.center,
      x: centerX,
      y: centerY,
      width: (slideWidth * 0.84).clamp(180.0, 320.0),
      height: 110.0,
    );

    _pushUndoSnapshot();
    _project = _project.copyWith(layers: [..._project.layers, layer]);
    _selectedLayerId = layer.id;
    notifyListeners();
    return layer;
  }

  /// Adds a vector scrapbook sticker or washi tape centered on the active slide.
  CanvasLayer addStickerLayer(StudioSticker sticker) {
    final slideWidth = _project.aspectRatio.canvasWidth;
    final centerX = slideWidth * _activeSlideIndex + slideWidth / 2;
    final centerY = _project.aspectRatio.canvasHeight / 2;

    final layerNumber = _nextLayerNumber++;
    final layer = CanvasLayer(
      id: 'layer-$layerNumber',
      type: CanvasLayerType.sticker,
      label: sticker.label,
      stickerKey: sticker.keyName,
      x: centerX,
      y: centerY,
      width: sticker.defaultWidth,
      height: sticker.defaultHeight,
      rotation: sticker.isTape ? -0.06 : 0.0,
    );

    _pushUndoSnapshot();
    _project = _project.copyWith(layers: [..._project.layers, layer]);
    _selectedLayerId = layer.id;
    notifyListeners();
    return layer;
  }

  /// Updates tone filter, corner radius, or opacity on a photo/sticker layer.
  void updateLayerStyle(
    String id, {
    String? filterKey,
    double? cornerRadius,
    double? opacity,
    bool recordUndo = true,
  }) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    if (recordUndo) _pushUndoSnapshot();
    final current = _project.layers[index];
    final next = current.copyWith(
      filterKey: filterKey,
      cornerRadius: cornerRadius?.clamp(0.0, 48.0),
      opacity: opacity?.clamp(0.1, 1.0),
    );

    final updated = List<CanvasLayer>.from(_project.layers);
    updated[index] = next;
    _project = _project.copyWith(layers: updated);
    notifyListeners();
  }

  /// Updates content or styling of a text layer.
  void updateTextStyle(
    String id, {
    String? text,
    double? fontSize,
    String? fontFamily,
    int? textColorValue,
    bool? isBold,
    bool? isItalic,
    TextAlign? textAlign,
    int? textBackgroundValue,
    bool clearTextBackground = false,
  }) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    final current = _project.layers[index];
    if (!current.isText) return;

    final next = current.copyWith(
      text: text,
      fontSize: fontSize?.clamp(
        CanvasLayer.minFontSize,
        CanvasLayer.maxFontSize,
      ),
      fontFamily: fontFamily,
      textColorValue: textColorValue,
      isBold: isBold,
      isItalic: isItalic,
      textAlign: textAlign,
      textBackgroundValue: textBackgroundValue,
      clearTextBackground: clearTextBackground,
    );

    _pushUndoSnapshot();
    final updated = List<CanvasLayer>.from(_project.layers);
    updated[index] = next;
    _project = _project.copyWith(layers: updated);
    notifyListeners();
  }

  /// Applies a preset [CarouselTemplate] to the active project.
  /// When [emptyPhotoSlots] is true, photo layers start as empty `+` placeholders.
  void applyTemplate(
    CarouselTemplate template, {
    bool emptyPhotoSlots = false,
  }) {
    _pushUndoSnapshot();
    final freshLayers = template.layers.map((layer) {
      final num = _nextLayerNumber++;
      return layer.copyWith(
        id: 'layer-$num',
        imagePath: emptyPhotoSlots && layer.isPhoto ? '' : layer.imagePath,
      );
    }).toList();

    _project = _project.copyWith(
      aspectRatio: template.aspectRatio,
      slideCount: template.slideCount,
      backgroundColorValue: template.backgroundColorValue,
      backgroundGradientKey: template.backgroundGradientKey,
      backgroundPatternKey: template.backgroundPatternKey,
      layers: freshLayers,
    );
    _activeSlideIndex = 0;
    _selectedLayerId = null;
    _isLayerInteracting = false;
    notifyListeners();
  }

  /// Fills empty placeholder photo slots sequentially with [imagePaths].
  void fillPlaceholders(List<String> imagePaths) {
    if (imagePaths.isEmpty) return;

    _pushUndoSnapshot();
    final updated = List<CanvasLayer>.from(_project.layers);
    int pathIndex = 0;

    for (int i = 0; i < updated.length && pathIndex < imagePaths.length; i++) {
      final layer = updated[i];
      if (layer.isPlaceholder) {
        updated[i] = layer.copyWith(imagePath: imagePaths[pathIndex++]);
      }
    }

    _project = _project.copyWith(layers: updated);
    notifyListeners();
  }

  /// Fills an existing photo slot (or replaces an existing photo layer's image).
  void setLayerImage(String id, String imagePath) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    final current = _project.layers[index];
    if (!current.isPhoto) return;

    _pushUndoSnapshot();
    final updated = List<CanvasLayer>.from(_project.layers);
    updated[index] = current.copyWith(imagePath: imagePath);
    _project = _project.copyWith(layers: updated);
    _selectedLayerId = id;
    notifyListeners();
  }

  /// Updates explicit logical width/height of a layer (clamped to sensible studio bounds).
  void resizeLayer(
    String id, {
    double? width,
    double? height,
    double? scale,
    bool recordUndo = true,
  }) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    if (recordUndo) _pushUndoSnapshot();
    final current = _project.layers[index];
    final nextWidth = width?.clamp(36.0, _project.totalCanvasWidth * 1.5);
    final nextHeight = height?.clamp(24.0, _project.totalCanvasHeight * 1.5);
    final nextScale = scale?.clamp(CanvasLayer.minScale, CanvasLayer.maxScale);

    final updated = List<CanvasLayer>.from(_project.layers);
    updated[index] = current.copyWith(
      width: nextWidth,
      height: nextHeight,
      scale: nextScale,
    );
    _project = _project.copyWith(layers: updated);
    notifyListeners();
  }

  /// Reshapes a photo frame's aspect ratio while preserving its center and visual area.
  void setLayerAspectRatio(String id, double targetRatio) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;
    if (!targetRatio.isFinite || targetRatio <= 0) return;

    _pushUndoSnapshot();
    final current = _project.layers[index];
    final area = current.width * current.height;
    final newWidth = math.sqrt(area * targetRatio).clamp(48.0, 560.0);
    final newHeight = (newWidth / targetRatio).clamp(48.0, 560.0);

    final updated = List<CanvasLayer>.from(_project.layers);
    updated[index] = current.copyWith(width: newWidth, height: newHeight);
    _project = _project.copyWith(layers: updated);
    notifyListeners();
  }

  /// Updates Polaroid frame border padding thickness.
  void setLayerFramePadding(
    String id,
    double padding, {
    bool recordUndo = false,
  }) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    if (recordUndo) _pushUndoSnapshot();
    final current = _project.layers[index];
    if (!current.isPhoto) return;

    final updated = List<CanvasLayer>.from(_project.layers);
    updated[index] = current.copyWith(
      hasFrame: true,
      framePadding: padding.clamp(2.0, 28.0),
    );
    _project = _project.copyWith(layers: updated);
    notifyListeners();
  }

  /// Toggles whether a layer is locked (ignores touch/drag on canvas).
  void toggleLayerLocked(String id) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    _pushUndoSnapshot();
    final current = _project.layers[index];
    final nextLocked = !current.isLocked;
    final updated = List<CanvasLayer>.from(_project.layers);
    updated[index] = current.copyWith(isLocked: nextLocked);
    _project = _project.copyWith(layers: updated);
    if (nextLocked && _selectedLayerId == id) {
      _selectedLayerId = null;
      _isLayerInteracting = false;
    }
    notifyListeners();
  }

  /// Toggles whether a layer is hidden on canvas and HD export.
  void toggleLayerHidden(String id) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    _pushUndoSnapshot();
    final current = _project.layers[index];
    final nextHidden = !current.isHidden;
    final updated = List<CanvasLayer>.from(_project.layers);
    updated[index] = current.copyWith(isHidden: nextHidden);
    _project = _project.copyWith(layers: updated);
    if (nextHidden && _selectedLayerId == id) {
      _selectedLayerId = null;
      _isLayerInteracting = false;
    }
    notifyListeners();
  }

  /// Toggles the Polaroid-style border frame on a photo layer.
  void toggleLayerFrame(String id) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    final current = _project.layers[index];
    if (!current.isPhoto) return;

    _pushUndoSnapshot();
    final updated = List<CanvasLayer>.from(_project.layers);
    updated[index] = current.copyWith(hasFrame: !current.hasFrame);
    _project = _project.copyWith(layers: updated);
    notifyListeners();
  }

  void updateLayerTransform(
    String id, {
    double? x,
    double? y,
    double? scale,
    double? rotation,
    bool enableSnap = false,
  }) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    final current = _project.layers[index];
    double? finalX = x;
    double? finalY = y;

    if (enableSnap && x != null && y != null) {
      final snapped = computeSnap(x, y);
      finalX = snapped.x;
      finalY = snapped.y;
      _activeSnapX = snapped.snapX;
      _activeSnapY = snapped.snapY;
    }

    final next = current.copyWith(
      x: finalX,
      y: finalY,
      scale: scale?.clamp(CanvasLayer.minScale, CanvasLayer.maxScale),
      rotation: rotation,
    );

    final updated = List<CanvasLayer>.from(_project.layers);
    updated[index] = next;
    _project = _project.copyWith(layers: updated);
    notifyListeners();
  }

  void bringLayerForward(String id) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1 || index == _project.layers.length - 1) return;

    _pushUndoSnapshot();
    final updated = List<CanvasLayer>.from(_project.layers);
    final item = updated.removeAt(index);
    updated.insert(index + 1, item);
    _project = _project.copyWith(layers: updated);
    notifyListeners();
  }

  void sendLayerBackward(String id) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index <= 0) return;

    _pushUndoSnapshot();
    final updated = List<CanvasLayer>.from(_project.layers);
    final item = updated.removeAt(index);
    updated.insert(index - 1, item);
    _project = _project.copyWith(layers: updated);
    notifyListeners();
  }

  void bringLayerToFront(String id) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1 || index == _project.layers.length - 1) return;

    _pushUndoSnapshot();
    final updated = List<CanvasLayer>.from(_project.layers);
    final item = updated.removeAt(index);
    updated.add(item);
    _project = _project.copyWith(layers: updated);
    notifyListeners();
  }

  void sendLayerToBack(String id) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index <= 0) return;

    _pushUndoSnapshot();
    final updated = List<CanvasLayer>.from(_project.layers);
    final item = updated.removeAt(index);
    updated.insert(0, item);
    _project = _project.copyWith(layers: updated);
    notifyListeners();
  }

  void duplicateLayer(String id) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    _pushUndoSnapshot();
    final original = _project.layers[index];
    final layerNumber = _nextLayerNumber++;
    final copy = original.copyWith(
      id: 'layer-$layerNumber',
      label: '${original.label} Copy',
      x: original.x + 24,
      y: original.y + 24,
    );

    final updated = List<CanvasLayer>.from(_project.layers);
    updated.insert(index + 1, copy);
    _project = _project.copyWith(layers: updated);
    _selectedLayerId = copy.id;
    notifyListeners();
  }

  void removeLayer(String id) {
    final index = _project.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    _pushUndoSnapshot();
    final updated = List<CanvasLayer>.from(_project.layers)..removeAt(index);
    _project = _project.copyWith(layers: updated);
    if (_selectedLayerId == id) {
      _selectedLayerId = null;
      _isLayerInteracting = false;
    }
    notifyListeners();
  }

  // --- Draft persistence ---

  Future<void> initializeDrafts() async {
    final repo = _projectRepository;
    if (repo == null) return;

    final loaded = await repo.loadDrafts();
    _drafts = loaded;
    if (loaded.isNotEmpty) {
      _applyLoadedProject(loaded.first);
      _hasSavedDraft = true;
    } else {
      await saveCurrentDraft();
    }
    notifyListeners();
  }

  Future<void> saveCurrentDraft() async {
    final repo = _projectRepository;
    if (repo == null) return;

    _isSaving = true;
    notifyListeners();
    try {
      _drafts = await repo.saveDraft(_project);
      _hasSavedDraft = true;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void loadProject(CarouselProject project) {
    _applyLoadedProject(project);
    notifyListeners();
  }

  Future<void> createNewDraft() async {
    final id = 'draft-${DateTime.now().millisecondsSinceEpoch}';
    final fresh = CarouselProject(
      id: id,
      title: 'Carousel ${_drafts.length + 1}',
      aspectRatio: CanvasAspectRatio.portrait4x5,
      slideCount: 4,
      backgroundColorValue: 0xFFF7F4EF,
    );
    _applyLoadedProject(fresh);
    notifyListeners();
    await saveCurrentDraft();
  }

  Future<void> deleteDraft(String id) async {
    final repo = _projectRepository;
    if (repo == null) return;

    _drafts = await repo.deleteDraft(id);
    if (_project.id == id) {
      if (_drafts.isNotEmpty) {
        _applyLoadedProject(_drafts.first);
      } else {
        await createNewDraft();
        return;
      }
    }
    notifyListeners();
  }

  void _applyLoadedProject(CarouselProject project) {
    _project = project;
    _activeSlideIndex = 0;
    _selectedLayerId = null;
    _isLayerInteracting = false;
    _undoStack.clear();
    _redoStack.clear();
    _activeSnapX = null;
    _activeSnapY = null;
    _gestureSnapshotRecorded = false;

    int maxNum = 0;
    for (final layer in project.layers) {
      final match = RegExp(r'(\d+)$').firstMatch(layer.id);
      if (match != null) {
        final parsed = int.tryParse(match.group(1)!) ?? 0;
        if (parsed > maxNum) maxNum = parsed;
      }
    }
    _nextLayerNumber = maxNum + 1;
  }
}
