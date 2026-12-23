import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/template_repository.dart';
import '../../../../data/services/carousel_export_service.dart';
import '../../../../data/services/image_picker_service.dart';
import '../../../../domain/models/canvas_aspect_ratio.dart';
import '../../../core/studio_theme.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../view_models/editor_view_model.dart';
import '../widgets/drafts_sheet.dart';
import '../widgets/editor_bottom_toolbar.dart';
import '../widgets/editor_top_bar.dart';
import '../widgets/export_sheet.dart';
import '../widgets/layer_list_sheet.dart';
import '../widgets/publish_template_sheet.dart';
import '../widgets/seamless_canvas.dart';
import '../widgets/sticker_picker_sheet.dart';
import '../widgets/studio_options_sheet.dart';
import '../widgets/template_picker_sheet.dart';
import '../../home/views/template_preview_screen.dart';
import 'instagram_preview_screen.dart';

/// Main studio editor screen hosting the seamless multi-slide carousel canvas.
class EditorScreen extends StatefulWidget {
  const EditorScreen({
    super.key,
    required this.viewModel,
    this.imagePickerService,
    this.exportService,
    this.promptMultiPhotoLimit,
    this.authViewModel,
    this.templateRepository,
  });

  final EditorViewModel viewModel;
  final ImagePickerService? imagePickerService;
  final CarouselExportService? exportService;
  final AuthViewModel? authViewModel;
  final TemplateRepository? templateRepository;

  /// When set (e.g. launching from "Gunakan Template"), opens the multi-photo picker automatically.
  final int? promptMultiPhotoLimit;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen>
    with SingleTickerProviderStateMixin {
  final TransformationController _transformationController =
      TransformationController();
  late final AnimationController _resetAnimController;
  late final ImagePickerService _imagePickerService;
  late final CarouselExportService _exportService;
  Animation<Matrix4>? _matrixAnimation;

  Size _viewportSize = Size.zero;
  bool _hasFittedInitially = false;
  Timer? _autoSaveTimer;
  String? _lastSavedSnapshotKey;

  @override
  void initState() {
    super.initState();
    _imagePickerService = widget.imagePickerService ?? ImagePickerService();
    _exportService = widget.exportService ?? CarouselExportService();
    _resetAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    )..addListener(_onResetAnimationTick);
    widget.viewModel.addListener(_scheduleAutoSave);
    final autoLimit = widget.promptMultiPhotoLimit;
    if (autoLimit != null && autoLimit > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _promptMultiPhotoSelection(autoLimit);
      });
    }
  }

  Future<void> _promptMultiPhotoSelection(int limit) async {
    try {
      final paths = await _imagePickerService.pickMultiFromGallery(
        limit: limit,
      );
      if (paths.isEmpty || !mounted) return;
      widget.viewModel.fillPlaceholders(paths);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuka galeri foto. Periksa izin aplikasi.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    widget.viewModel.removeListener(_scheduleAutoSave);
    _resetAnimController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  void _scheduleAutoSave() {
    final p = widget.viewModel.project;
    final key =
        '${p.id}|${p.title}|${p.aspectRatio.name}|${p.slideCount}|${p.backgroundColorValue}|${p.backgroundGradientKey}|${p.backgroundPatternKey}|${p.layers.length}|${p.layers.map((l) => '${l.id}:${l.x.round()}:${l.y.round()}:${l.scale.toStringAsFixed(2)}:${l.rotation.toStringAsFixed(2)}:${l.text}:${l.fontSize}:${l.fontFamily}:${l.textColorValue}:${l.isBold}:${l.isItalic}:${l.textAlign.name}:${l.hasFrame}:${l.frameColorValue}:${l.imagePath}:${l.isLocked}:${l.isHidden}').join(',')}';
    if (key == _lastSavedSnapshotKey) return;
    _lastSavedSnapshotKey = key;

    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) widget.viewModel.saveCurrentDraft();
    });
  }

  void _onResetAnimationTick() {
    final animation = _matrixAnimation;
    if (animation == null) return;
    _transformationController.value = animation.value;
    _syncZoomScale();
  }

  void _syncZoomScale() {
    final matrix = _transformationController.value;
    final scale = matrix.getMaxScaleOnAxis();
    widget.viewModel.updateZoomScale(scale);

    // Keep the seamless canvas centered vertically when zoomed out smaller than viewport.
    if (!_viewportSize.isEmpty) {
      final project = widget.viewModel.project;
      final boardHeight =
          project.totalCanvasHeight +
          SeamlessCanvas.headerOffset +
          SeamlessCanvas.canvasPadding * 2;
      final scaledHeight = boardHeight * scale;
      if (scaledHeight < _viewportSize.height) {
        final targetY = (_viewportSize.height - scaledHeight) / 2;
        final currentY = matrix.storage[13];
        if ((currentY - targetY).abs() > 0.5) {
          final updated = matrix.clone();
          updated.storage[13] = targetY;
          _transformationController.value = updated;
        }
      }
    }
  }

  void _animateToMatrix(Matrix4 target) {
    _resetAnimController.stop();
    _matrixAnimation = Matrix4Tween(
      begin: _transformationController.value.clone(),
      end: target,
    ).animate(
      CurvedAnimation(parent: _resetAnimController, curve: Curves.easeOutCubic),
    );
    _resetAnimController.forward(from: 0);
  }

  /// Fits the whole seamless canvas comfortably inside the current viewport.
  void _fitCanvasToViewport({bool animate = true}) {
    if (_viewportSize.isEmpty) return;

    final project = widget.viewModel.project;
    final boardWidth =
        project.totalCanvasWidth + SeamlessCanvas.canvasPadding * 2;
    final boardHeight =
        project.totalCanvasHeight +
        SeamlessCanvas.headerOffset +
        SeamlessCanvas.canvasPadding * 2;

    final contentWidth = project.totalCanvasWidth;
    final contentHeight =
        project.totalCanvasHeight + SeamlessCanvas.headerOffset;

    const horizontalMargin = 32.0;
    const verticalMargin = 36.0;

    final scaleX =
        (_viewportSize.width - horizontalMargin * 2) / contentWidth;
    final scaleY =
        (_viewportSize.height - verticalMargin * 2) / contentHeight;
    final targetScale = (scaleX < scaleY ? scaleX : scaleY).clamp(0.28, 1.15);

    final translateX =
        (_viewportSize.width - boardWidth * targetScale) / 2;
    final translateY =
        (_viewportSize.height - boardHeight * targetScale) / 2;

    final target = Matrix4.identity()
      ..translateByDouble(translateX, translateY, 0, 1)
      ..scaleByDouble(targetScale, targetScale, 1, 1);

    if (animate) {
      _animateToMatrix(target);
    } else {
      _transformationController.value = target;
      _syncZoomScale();
    }
  }

  /// Centers the viewport on a specific slide index while preserving zoom feel.
  void _focusSlide(int index) {
    if (_viewportSize.isEmpty) return;
    widget.viewModel.setActiveSlide(index);

    final project = widget.viewModel.project;
    final slideWidth = project.aspectRatio.canvasWidth;
    final slideHeight = project.aspectRatio.canvasHeight;

    final scaleX = (_viewportSize.width * 0.78) / slideWidth;
    final scaleY = (_viewportSize.height * 0.78) /
        (slideHeight + SeamlessCanvas.headerOffset);
    final targetScale = (scaleX < scaleY ? scaleX : scaleY).clamp(0.5, 1.1);

    final slideCenterX =
        SeamlessCanvas.canvasPadding + slideWidth * index + slideWidth / 2;
    final slideCenterY =
        SeamlessCanvas.canvasPadding +
        SeamlessCanvas.headerOffset +
        slideHeight / 2;

    final translateX = _viewportSize.width / 2 - slideCenterX * targetScale;
    final translateY = _viewportSize.height / 2 - slideCenterY * targetScale;

    final target = Matrix4.identity()
      ..translateByDouble(translateX, translateY, 0, 1)
      ..scaleByDouble(targetScale, targetScale, 1, 1);

    _animateToMatrix(target);
  }

  Future<void> _handleAddPhoto() async {
    try {
      final picked = await _imagePickerService.pickFromGallery();
      if (picked == null || !mounted) return;
      widget.viewModel.addPhotoLayer(
        imagePath: picked.path,
        imageAspectRatio: picked.aspectRatio,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuka galeri foto. Periksa izin aplikasi.'),
        ),
      );
    }
  }

  Future<void> _handleFillSlot(String layerId) async {
    try {
      final picked = await _imagePickerService.pickFromGallery();
      if (picked == null || !mounted) return;
      widget.viewModel.setLayerImage(layerId, picked.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuka galeri foto. Periksa izin aplikasi.'),
        ),
      );
    }
  }

  Future<void> _handleBackTap() async {
    await widget.viewModel.saveCurrentDraft();
    if (!mounted) return;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      _openDraftsSheet();
    }
  }

  void _openDraftsSheet() {
    widget.viewModel.saveCurrentDraft();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DraftsSheet(
        viewModel: widget.viewModel,
        onProjectOpened: () {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _fitCanvasToViewport(animate: true);
          });
        },
      ),
    );
  }

  void _openPublishSheet() {
    final authVm = widget.authViewModel;
    final tplRepo = widget.templateRepository;
    if (authVm == null || tplRepo == null) return;

    widget.viewModel.selectLayer(null);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => PublishTemplateSheet(
        project: widget.viewModel.project,
        exportService: _exportService,
        authViewModel: authVm,
        templateRepository: tplRepo,
      ),
    );
  }

  void _openOptionsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StudioOptionsSheet(
        viewModel: widget.viewModel,
        onAspectRatioChanged: _handleAspectRatioChanged,
        onAddSlide: _handleAddSlide,
        onRemoveSlide: _handleRemoveSlide,
        onPreviewTap: _openPreviewScreen,
        onResetZoomTap: () => _fitCanvasToViewport(animate: true),
        onRenameTap: _showRenameDialog,
        onDraftsTap: _openDraftsSheet,
        onPublishTap:
            widget.authViewModel != null && widget.templateRepository != null
            ? _openPublishSheet
            : null,
      ),
    );
  }

  void _openStickersSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StickerPickerSheet(
        onStickerSelected: widget.viewModel.addStickerLayer,
      ),
    );
  }

  void _openTemplatesSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => TemplatePickerSheet(
        onTemplateSelected: (template) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TemplatePreviewScreen(
                template: template,
                exportService: _exportService,
                onUseTemplate: (chosen) {
                  widget.viewModel.applyTemplate(
                    chosen,
                    emptyPhotoSlots: true,
                  );
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    _fitCanvasToViewport(animate: true);
                    if (chosen.photoCount > 0) {
                      _promptMultiPhotoSelection(chosen.photoCount);
                    }
                  });
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showEditTextDialog() async {
    final layer = widget.viewModel.selectedLayer;
    if (layer == null || !layer.isText) return;

    final controller = TextEditingController(text: layer.text);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Teks'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 4,
          minLines: 1,
          decoration: const InputDecoration(
            hintText: 'Tulis teks carousel...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null && result.trim().isNotEmpty) {
      widget.viewModel.updateTextStyle(layer.id, text: result);
    }
  }

  void _cycleTextAlign() {
    final layer = widget.viewModel.selectedLayer;
    if (layer == null || !layer.isText) return;
    final nextAlign = switch (layer.textAlign) {
      TextAlign.left => TextAlign.center,
      TextAlign.center => TextAlign.right,
      _ => TextAlign.left,
    };
    widget.viewModel.updateTextStyle(layer.id, textAlign: nextAlign);
  }

  void _openLayersSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => LayerListSheet(viewModel: widget.viewModel),
    );
  }

  void _openPreviewScreen() {
    widget.viewModel.selectLayer(null);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InstagramPreviewScreen(
          project: widget.viewModel.project,
          exportService: _exportService,
        ),
      ),
    );
  }

  void _openExportSheet() {
    widget.viewModel.selectLayer(null);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ExportSheet(
        project: widget.viewModel.project,
        exportService: _exportService,
      ),
    );
  }

  void _handleAspectRatioChanged(CanvasAspectRatio ratio) {
    widget.viewModel.setAspectRatio(ratio);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fitCanvasToViewport(animate: true);
    });
  }

  void _handleAddSlide() {
    widget.viewModel.addSlide();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusSlide(widget.viewModel.activeSlideIndex);
    });
  }

  void _handleRemoveSlide() {
    widget.viewModel.removeSlide();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fitCanvasToViewport(animate: true);
    });
  }

  Future<void> _showRenameDialog() async {
    final controller = TextEditingController(
      text: widget.viewModel.project.title,
    );
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nama Project'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Contoh: Feed Promo Lebaran',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) {
      widget.viewModel.renameProject(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final project = widget.viewModel.project;
        final selectedLayer = widget.viewModel.selectedLayer;

        return Scaffold(
          backgroundColor: StudioTheme.workspaceBg,
          body: SafeArea(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Full-bleed matte-black seamless canvas
                LayoutBuilder(
                  builder: (context, constraints) {
                    final newSize = Size(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    );
                    if (_viewportSize != newSize) {
                      _viewportSize = newSize;
                      if (!_hasFittedInitially) {
                        _hasFittedInitially = true;
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) _fitCanvasToViewport(animate: false);
                        });
                      }
                    }

                    return SeamlessCanvas(
                      project: project,
                      activeSlideIndex: widget.viewModel.activeSlideIndex,
                      selectedLayerId: widget.viewModel.selectedLayerId,
                      isLayerInteracting: widget.viewModel.isLayerInteracting,
                      canvasZoomScale: widget.viewModel.zoomScale,
                      showGuides: widget.viewModel.showSlideGuides,
                      activeSnapX: widget.viewModel.activeSnapX,
                      activeSnapY: widget.viewModel.activeSnapY,
                      transformationController: _transformationController,
                      onInteractionUpdate: _syncZoomScale,
                      onSlideSelected: widget.viewModel.setActiveSlide,
                      onLayerSelected: widget.viewModel.selectLayer,
                      onPlaceholderTap: _handleFillSlot,
                      onLayerInteractionChanged:
                          widget.viewModel.setLayerInteracting,
                      onLayerTransformChanged:
                          (
                            id, {
                            required x,
                            required y,
                            required scale,
                            required rotation,
                          }) => widget.viewModel.updateLayerTransform(
                            id,
                            x: x,
                            y: y,
                            scale: scale,
                            rotation: rotation,
                            enableSnap: true,
                          ),
                      onLayerResizeChanged:
                          (id, {required width, required height}) =>
                              widget.viewModel.resizeLayer(
                                id,
                                width: width,
                                height: height,
                                recordUndo: false,
                              ),
                    );
                  },
                ),
                // Floating SCRL top pills
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: EditorTopBar(
                    title: project.title,
                    aspectRatioLabel: project.aspectRatio.label,
                    slideCount: project.slideCount,
                    zoomScale: widget.viewModel.zoomScale,
                    showGuides: widget.viewModel.showSlideGuides,
                    canUndo: widget.viewModel.canUndo,
                    canRedo: widget.viewModel.canRedo,
                    onUndoTap: widget.viewModel.undo,
                    onRedoTap: widget.viewModel.redo,
                    onDraftsTap: _handleBackTap,
                    onRenameTap: _showRenameDialog,
                    onResetZoomTap: () => _fitCanvasToViewport(animate: true),
                    onToggleGuides: widget.viewModel.toggleSlideGuides,
                    onMoreTap: _openOptionsSheet,
                    onPreviewTap: _openPreviewScreen,
                    onExportTap: _openExportSheet,
                  ),
                ),
                // Floating SCRL glassmorphic bottom dock
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: EditorBottomToolbar(
                    project: project,
                    activeSlideIndex: widget.viewModel.activeSlideIndex,
                    selectedLayer: selectedLayer,
                    selectedLayerIndex: widget.viewModel.selectedLayerIndex,
                    canAddSlide: widget.viewModel.canAddSlide,
                    canRemoveSlide: widget.viewModel.canRemoveSlide,
                    onAddPhotoTap: _handleAddPhoto,
                    onAddTextTap: () => widget.viewModel.addTextLayer(),
                    onOpenStickersTap: _openStickersSheet,
                    onOpenTemplatesTap: _openTemplatesSheet,
                    onOpenLayersTap: _openLayersSheet,
                    onPhotoFilterChanged: (filterKey) {
                      if (selectedLayer != null) {
                        widget.viewModel.updateLayerStyle(
                          selectedLayer.id,
                          filterKey: filterKey,
                        );
                      }
                    },
                    onPhotoCornerRadiusChanged: (radius) {
                      if (selectedLayer != null) {
                        widget.viewModel.updateLayerStyle(
                          selectedLayer.id,
                          cornerRadius: radius,
                          recordUndo: false,
                        );
                      }
                    },
                    onLayerOpacityChanged: (opacity) {
                      if (selectedLayer != null) {
                        widget.viewModel.updateLayerStyle(
                          selectedLayer.id,
                          opacity: opacity,
                          recordUndo: false,
                        );
                      }
                    },
                    onFrameColorChanged: (colorVal) {
                      if (selectedLayer != null) {
                        widget.viewModel.setLayerFrameColor(
                          selectedLayer.id,
                          colorVal,
                        );
                      }
                    },
                    onFramePaddingChanged: (padding) {
                      if (selectedLayer != null) {
                        widget.viewModel.setLayerFramePadding(
                          selectedLayer.id,
                          padding,
                        );
                      }
                    },
                    onLayerAspectRatioChanged: (ratio) {
                      if (selectedLayer != null) {
                        widget.viewModel.setLayerAspectRatio(
                          selectedLayer.id,
                          ratio,
                        );
                      }
                    },
                    onEditTextTap: _showEditTextDialog,
                    onTextFontChanged: (fontKey) {
                      if (selectedLayer != null) {
                        widget.viewModel.updateTextStyle(
                          selectedLayer.id,
                          fontFamily: fontKey,
                        );
                      }
                    },
                    onTextColorChanged: (colorVal) {
                      if (selectedLayer != null) {
                        widget.viewModel.updateTextStyle(
                          selectedLayer.id,
                          textColorValue: colorVal,
                        );
                      }
                    },
                    onTextFontSizeChanged: (size) {
                      if (selectedLayer != null) {
                        widget.viewModel.updateTextStyle(
                          selectedLayer.id,
                          fontSize: size,
                        );
                      }
                    },
                    onToggleBold: () {
                      if (selectedLayer != null) {
                        widget.viewModel.updateTextStyle(
                          selectedLayer.id,
                          isBold: !selectedLayer.isBold,
                        );
                      }
                    },
                    onToggleItalic: () {
                      if (selectedLayer != null) {
                        widget.viewModel.updateTextStyle(
                          selectedLayer.id,
                          isItalic: !selectedLayer.isItalic,
                        );
                      }
                    },
                    onCycleTextAlign: _cycleTextAlign,
                    onBringForward: () {
                      if (selectedLayer != null) {
                        widget.viewModel.bringLayerForward(selectedLayer.id);
                      }
                    },
                    onSendBackward: () {
                      if (selectedLayer != null) {
                        widget.viewModel.sendLayerBackward(selectedLayer.id);
                      }
                    },
                    onDuplicateLayer: () {
                      if (selectedLayer != null) {
                        widget.viewModel.duplicateLayer(selectedLayer.id);
                      }
                    },
                    onDeleteLayer: () {
                      if (selectedLayer != null) {
                        widget.viewModel.removeLayer(selectedLayer.id);
                      }
                    },
                    onDeselectLayer: () => widget.viewModel.selectLayer(null),
                    onReplacePhotoTap:
                        selectedLayer != null && selectedLayer.isPhoto
                        ? () => _handleFillSlot(selectedLayer.id)
                        : null,
                    onToggleFrameTap:
                        selectedLayer != null && selectedLayer.isPhoto
                        ? () => widget.viewModel.toggleLayerFrame(
                            selectedLayer.id,
                          )
                        : null,
                    onAspectRatioChanged: _handleAspectRatioChanged,
                    onAddSlide: _handleAddSlide,
                    onRemoveSlide: _handleRemoveSlide,
                    onSlideJump: _focusSlide,
                    onBackgroundColorChanged:
                        widget.viewModel.setBackgroundColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
