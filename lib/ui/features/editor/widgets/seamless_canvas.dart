import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/carousel_project.dart';
import '../../../core/studio_theme.dart';
import 'background_pattern_painter.dart';
import 'canvas_photo_layer.dart';

/// Interactive seamless horizontal multi-slide canvas with pan, zoom, photo layers, and guides.
class SeamlessCanvas extends StatelessWidget {
  const SeamlessCanvas({
    super.key,
    required this.project,
    required this.activeSlideIndex,
    required this.selectedLayerId,
    required this.isLayerInteracting,
    required this.canvasZoomScale,
    required this.showGuides,
    required this.transformationController,
    required this.onInteractionUpdate,
    required this.onSlideSelected,
    required this.onLayerSelected,
    required this.onLayerInteractionChanged,
    required this.onLayerTransformChanged,
    this.onLayerResizeChanged,
    this.onPlaceholderTap,
    this.activeSnapX,
    this.activeSnapY,
  });

  static const double canvasPadding = 120.0;
  static const double headerOffset = 34.0;

  final CarouselProject project;
  final int activeSlideIndex;
  final String? selectedLayerId;
  final bool isLayerInteracting;
  final double canvasZoomScale;
  final bool showGuides;
  final double? activeSnapX;
  final double? activeSnapY;
  final TransformationController transformationController;
  final VoidCallback onInteractionUpdate;
  final ValueChanged<int> onSlideSelected;
  final ValueChanged<String?> onLayerSelected;
  final ValueChanged<bool> onLayerInteractionChanged;
  final ValueChanged<String>? onPlaceholderTap;
  final void Function(String id, {required double width, required double height})?
  onLayerResizeChanged;
  final void Function(
    String id, {
    required double x,
    required double y,
    required double scale,
    required double rotation,
  })
  onLayerTransformChanged;

  @override
  Widget build(BuildContext context) {
    final slideWidth = project.aspectRatio.canvasWidth;
    final slideHeight = project.aspectRatio.canvasHeight;
    final totalWidth = project.totalCanvasWidth;
    final boardWidth = totalWidth + canvasPadding * 2;
    final boardHeight = slideHeight + headerOffset + canvasPadding * 2;

    return ColoredBox(
      color: StudioTheme.workspaceBg,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: _WorkspaceDotGridPainter()),
          InteractiveViewer(
            transformationController: transformationController,
            constrained: false,
            boundaryMargin: const EdgeInsets.all(double.infinity),
            minScale: 0.2,
            maxScale: 3.0,
            panEnabled: !isLayerInteracting,
            scaleEnabled: !isLayerInteracting,
            onInteractionUpdate: (_) => onInteractionUpdate(),
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => onLayerSelected(null),
              child: SizedBox(
                width: boardWidth,
                height: boardHeight,
                child: Padding(
                  padding: const EdgeInsets.all(canvasPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Slide number labels floating above the canvas
                      SizedBox(
                        width: totalWidth,
                        height: headerOffset,
                        child: Row(
                          children: List.generate(project.slideCount, (index) {
                            final isActive = index == activeSlideIndex;
                            return SizedBox(
                              width: slideWidth,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: GestureDetector(
                                  onTap: () => onSlideSelected(index),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? StudioTheme.accent
                                          : StudioTheme.surfaceBg,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: isActive
                                            ? StudioTheme.accent
                                            : StudioTheme.border,
                                      ),
                                    ),
                                    child: Text(
                                      'Slide ${index + 1}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: isActive
                                            ? const Color(0xFF181410)
                                            : StudioTheme.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      // Continuous seamless canvas surface
                      Container(
                        width: totalWidth,
                        height: slideHeight,
                        decoration: BoxDecoration(
                          color: Color(project.backgroundColorValue),
                          gradient: project.backgroundGradient !=
                                  StudioBackgroundGradient.none
                              ? LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(project.backgroundGradient.startColor),
                                    Color(project.backgroundGradient.endColor),
                                  ],
                                )
                              : null,
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x99000000),
                              blurRadius: 36,
                              offset: Offset(0, 18),
                            ),
                          ],
                        ),
                        child: ClipRect(
                          child: Stack(
                            children: [
                              // Optional seamless patterned background (Tartan, Gingham, Grid, etc.)
                              if (project.backgroundPattern !=
                                  StudioBackgroundPattern.none)
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: CustomPaint(
                                      painter: BackgroundPatternPainter(
                                        pattern: project.backgroundPattern,
                                      ),
                                    ),
                                  ),
                                ),
                              // Interactive hit targets for selecting slides / deselecting layers
                              Row(
                                children: List.generate(project.slideCount, (
                                  index,
                                ) {
                                  final isActive = index == activeSlideIndex;
                                  return GestureDetector(
                                    behavior: HitTestBehavior.translucent,
                                    onTap: () {
                                      onSlideSelected(index);
                                      onLayerSelected(null);
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 160,
                                      ),
                                      width: slideWidth,
                                      height: slideHeight,
                                      decoration: BoxDecoration(
                                        border: showGuides && isActive
                                            ? Border.symmetric(
                                                horizontal: BorderSide(
                                                  color: StudioTheme.accent
                                                      .withValues(alpha: 0.9),
                                                  width: 2,
                                                ),
                                              )
                                            : null,
                                      ),
                                    ),
                                  );
                                }),
                              ),
                              // Subtle empty-slide watermark numbers behind photos
                              if (showGuides && project.layers.isEmpty)
                                IgnorePointer(
                                  child: CustomPaint(
                                    size: Size(totalWidth, slideHeight),
                                    painter: _SlideWatermarkPainter(
                                      slideCount: project.slideCount,
                                      slideWidth: slideWidth,
                                      backgroundColor: Color(
                                        project.backgroundColorValue,
                                      ),
                                    ),
                                  ),
                                ),
                              // Cross-slide photo/text/sticker layers (ordered bottom-to-top)
                              ...project.layers
                                  .where((layer) => !layer.isHidden)
                                  .map(
                                    (layer) => CanvasPhotoLayer(
                                      key: ValueKey(layer.id),
                                      layer: layer,
                                      isSelected:
                                          layer.id == selectedLayerId &&
                                          !layer.isLocked,
                                      canvasZoomScale: canvasZoomScale,
                                      onSelect: () => onLayerSelected(layer.id),
                                      onInteractionChanged:
                                          onLayerInteractionChanged,
                                      onPlaceholderTap: onPlaceholderTap != null
                                          ? () => onPlaceholderTap!(layer.id)
                                          : null,
                                      onTransformChanged:
                                          ({
                                            required x,
                                            required y,
                                            required scale,
                                            required rotation,
                                          }) => onLayerTransformChanged(
                                            layer.id,
                                            x: x,
                                            y: y,
                                            scale: scale,
                                            rotation: rotation,
                                          ),
                                      onResizeChanged:
                                          onLayerResizeChanged != null
                                          ? ({
                                              required width,
                                              required height,
                                            }) => onLayerResizeChanged!(
                                              layer.id,
                                              width: width,
                                              height: height,
                                            )
                                          : null,
                                    ),
                                  ),
                              // Slide boundary guide lines rendered above layers
                              if (showGuides)
                                IgnorePointer(
                                  child: CustomPaint(
                                    size: Size(totalWidth, slideHeight),
                                    painter: _SlideDividerPainter(
                                      slideCount: project.slideCount,
                                      slideWidth: slideWidth,
                                      backgroundColor: Color(
                                        project.backgroundColorValue,
                                      ),
                                    ),
                                  ),
                                ),
                              // Magnetic snap guide lines shown while dragging
                              if (activeSnapX != null || activeSnapY != null)
                                IgnorePointer(
                                  child: CustomPaint(
                                    size: Size(totalWidth, slideHeight),
                                    painter: _SnapGuidesPainter(
                                      snapX: activeSnapX,
                                      snapY: activeSnapY,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SnapGuidesPainter extends CustomPainter {
  const _SnapGuidesPainter({required this.snapX, required this.snapY});

  final double? snapX;
  final double? snapY;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = StudioTheme.accent
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    if (snapX != null) {
      canvas.drawLine(
        Offset(snapX!, 0),
        Offset(snapX!, size.height),
        paint,
      );
    }
    if (snapY != null) {
      canvas.drawLine(
        Offset(0, snapY!),
        Offset(size.width, snapY!),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SnapGuidesPainter oldDelegate) {
    return oldDelegate.snapX != snapX || oldDelegate.snapY != snapY;
  }
}

class _SlideDividerPainter extends CustomPainter {
  const _SlideDividerPainter({
    required this.slideCount,
    required this.slideWidth,
    required this.backgroundColor,
  });

  final int slideCount;
  final double slideWidth;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final isLightBg = backgroundColor.computeLuminance() > 0.5;
    final dividerColor = isLightBg
        ? const Color(0x80181A20)
        : const Color(0x88FFFFFF);

    final dashPaint = Paint()
      ..color = dividerColor
      ..strokeWidth = 1.25
      ..style = PaintingStyle.stroke;

    const dashLength = 8.0;
    const gapLength = 6.0;
    for (int i = 1; i < slideCount; i++) {
      final x = slideWidth * i;
      double y = 0;
      while (y < size.height) {
        final endY = (y + dashLength).clamp(0.0, size.height);
        canvas.drawLine(Offset(x, y), Offset(x, endY), dashPaint);
        y += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SlideDividerPainter oldDelegate) {
    return oldDelegate.slideCount != slideCount ||
        oldDelegate.slideWidth != slideWidth ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}

class _SlideWatermarkPainter extends CustomPainter {
  const _SlideWatermarkPainter({
    required this.slideCount,
    required this.slideWidth,
    required this.backgroundColor,
  });

  final int slideCount;
  final double slideWidth;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final isLightBg = backgroundColor.computeLuminance() > 0.5;
    final labelColor = isLightBg
        ? const Color(0x40181A20)
        : const Color(0x45FFFFFF);

    for (int i = 0; i < slideCount; i++) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: (i + 1).toString().padLeft(2, '0'),
          style: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.5,
            color: labelColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final centerX = slideWidth * i + (slideWidth - textPainter.width) / 2;
      final centerY = (size.height - textPainter.height) / 2;
      textPainter.paint(canvas, Offset(centerX, centerY));
    }
  }

  @override
  bool shouldRepaint(covariant _SlideWatermarkPainter oldDelegate) {
    return oldDelegate.slideCount != slideCount ||
        oldDelegate.slideWidth != slideWidth ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}

class _WorkspaceDotGridPainter extends CustomPainter {
  const _WorkspaceDotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 28.0;
    final paint = Paint()
      ..color = const Color(0xFF1E2026)
      ..style = PaintingStyle.fill;

    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
