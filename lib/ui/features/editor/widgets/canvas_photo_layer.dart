import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/canvas_layer.dart';
import '../../../../domain/models/studio_decor.dart';
import '../../../../domain/models/studio_font.dart';
import '../../../core/studio_theme.dart';
import 'sticker_painter.dart';

/// Draggable, scalable, and rotatable photo layer positioned in seamless canvas space.
class CanvasPhotoLayer extends StatefulWidget {
  const CanvasPhotoLayer({
    super.key,
    required this.layer,
    required this.isSelected,
    required this.canvasZoomScale,
    required this.onSelect,
    required this.onInteractionChanged,
    required this.onTransformChanged,
    this.onResizeChanged,
    this.onPlaceholderTap,
  });

  final CanvasLayer layer;
  final bool isSelected;
  final double canvasZoomScale;
  final VoidCallback onSelect;
  final ValueChanged<bool> onInteractionChanged;
  final VoidCallback? onPlaceholderTap;
  final void Function({required double width, required double height})?
  onResizeChanged;
  final void Function({
    required double x,
    required double y,
    required double scale,
    required double rotation,
  })
  onTransformChanged;

  @override
  State<CanvasPhotoLayer> createState() => _CanvasPhotoLayerState();
}

class _CanvasPhotoLayerState extends State<CanvasPhotoLayer> {
  double _startScale = 1.0;
  double _startRotation = 0.0;
  double _currentX = 0.0;
  double _currentY = 0.0;

  void _handleScaleStart(ScaleStartDetails details) {
    widget.onSelect();
    widget.onInteractionChanged(true);
    _startScale = widget.layer.scale;
    _startRotation = widget.layer.rotation;
    _currentX = widget.layer.x;
    _currentY = widget.layer.y;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    final safeZoom = widget.canvasZoomScale > 0.05 ? widget.canvasZoomScale : 1.0;
    _currentX += details.focalPointDelta.dx / safeZoom;
    _currentY += details.focalPointDelta.dy / safeZoom;

    final nextScale = (_startScale * details.scale).clamp(
      CanvasLayer.minScale,
      CanvasLayer.maxScale,
    );
    final nextRotation = _startRotation + details.rotation;

    widget.onTransformChanged(
      x: _currentX,
      y: _currentY,
      scale: nextScale,
      rotation: nextRotation,
    );
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    widget.onInteractionChanged(false);
  }

  void _handleCornerDragUpdate(Alignment alignment, DragUpdateDetails details) {
    final safeZoom = widget.canvasZoomScale > 0.05 ? widget.canvasZoomScale : 1.0;
    final cosA = math.cos(-widget.layer.rotation);
    final sinA = math.sin(-widget.layer.rotation);
    final dxGlobal = details.delta.dx / safeZoom;
    final dyGlobal = details.delta.dy / safeZoom;

    // Rotate drag delta into the layer's local unrotated axes.
    final localDx = (dxGlobal * cosA - dyGlobal * sinA) / widget.layer.scale;
    final localDy = (dxGlobal * sinA + dyGlobal * cosA) / widget.layer.scale;

    final deltaW = alignment.x > 0 ? localDx * 2 : -localDx * 2;
    final deltaH = alignment.y > 0 ? localDy * 2 : -localDy * 2;

    final nextWidth = (widget.layer.width + deltaW).clamp(36.0, 800.0);
    final nextHeight = (widget.layer.height + deltaH).clamp(24.0, 800.0);

    widget.onResizeChanged?.call(width: nextWidth, height: nextHeight);
  }

  @override
  Widget build(BuildContext context) {
    final layer = widget.layer;
    final safeScale = layer.scale.clamp(0.4, 3.0);
    // Reserve hit-test bleed inside Positioned so corner handles receive 100% of touches.
    final handleBleed = widget.isSelected ? 26.0 / safeScale : 0.0;
    final left = layer.x - layer.width / 2 - handleBleed;
    final top = layer.y - layer.height / 2 - handleBleed;

    return Positioned(
      left: left,
      top: top,
      width: layer.width + handleBleed * 2,
      height: layer.height + handleBleed * 2,
      child: IgnorePointer(
        ignoring: layer.isLocked,
        child: Transform.rotate(
          angle: layer.rotation,
          child: Transform.scale(
            scale: layer.scale,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Inner content area with its own drag/scale/rotate gesture detector
                Positioned(
                  left: handleBleed,
                  top: handleBleed,
                  width: layer.width,
                  height: layer.height,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap:
                        layer.isPlaceholder && widget.onPlaceholderTap != null
                        ? widget.onPlaceholderTap
                        : widget.onSelect,
                    onScaleStart: _handleScaleStart,
                    onScaleUpdate: _handleScaleUpdate,
                    onScaleEnd: _handleScaleEnd,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Opacity(
                          opacity: layer.opacity,
                          child: layer.isText
                              ? _TextLayerContent(layer: layer)
                              : layer.isSticker
                              ? CustomPaint(
                                  painter: StickerPainter(
                                    sticker: StudioSticker.fromKey(
                                      layer.stickerKey,
                                    ),
                                  ),
                                )
                              : _PhotoLayerContent(layer: layer),
                        ),
                        if (widget.isSelected)
                          IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: StudioTheme.accent,
                                  width: 2 / safeScale,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // Corner resize handles positioned fully inside hit-test bounds (no arena conflict!)
                if (widget.isSelected) ...[
                  _SelectionCornerHandle(
                    alignment: Alignment.topLeft,
                    scale: layer.scale,
                    bleed: handleBleed,
                    onDragStart: () => widget.onInteractionChanged(true),
                    onDragUpdate: (d) =>
                        _handleCornerDragUpdate(Alignment.topLeft, d),
                    onDragEnd: () => widget.onInteractionChanged(false),
                  ),
                  _SelectionCornerHandle(
                    alignment: Alignment.topRight,
                    scale: layer.scale,
                    bleed: handleBleed,
                    onDragStart: () => widget.onInteractionChanged(true),
                    onDragUpdate: (d) =>
                        _handleCornerDragUpdate(Alignment.topRight, d),
                    onDragEnd: () => widget.onInteractionChanged(false),
                  ),
                  _SelectionCornerHandle(
                    alignment: Alignment.bottomLeft,
                    scale: layer.scale,
                    bleed: handleBleed,
                    onDragStart: () => widget.onInteractionChanged(true),
                    onDragUpdate: (d) =>
                        _handleCornerDragUpdate(Alignment.bottomLeft, d),
                    onDragEnd: () => widget.onInteractionChanged(false),
                  ),
                  _SelectionCornerHandle(
                    alignment: Alignment.bottomRight,
                    scale: layer.scale,
                    bleed: handleBleed,
                    onDragStart: () => widget.onInteractionChanged(true),
                    onDragUpdate: (d) =>
                        _handleCornerDragUpdate(Alignment.bottomRight, d),
                    onDragEnd: () => widget.onInteractionChanged(false),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoLayerContent extends StatelessWidget {
  const _PhotoLayerContent({required this.layer});

  final CanvasLayer layer;

  @override
  Widget build(BuildContext context) {
    final rawImage = layer.isPlaceholder
        ? const ColoredBox(
            color: Color(0xFFD5D4D8),
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xCC3C3C42),
                  shape: BoxShape.circle,
                ),
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          )
        : layer.isAssetImage
        ? Image.asset(
            layer.assetPath,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (context, error, stackTrace) => const ColoredBox(
              color: Color(0xFF2B2D35),
              child: Center(
                child: Icon(
                  Icons.broken_image_rounded,
                  color: StudioTheme.textSecondary,
                  size: 28,
                ),
              ),
            ),
          )
        : Image.file(
            File(layer.imagePath),
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (context, error, stackTrace) => const ColoredBox(
              color: Color(0xFF2B2D35),
              child: Center(
                child: Icon(
                  Icons.broken_image_rounded,
                  color: StudioTheme.textSecondary,
                  size: 28,
                ),
              ),
            ),
          );

    final filter = StudioPhotoFilter.fromKey(layer.filterKey).colorFilter;
    final filtered = filter != null && !layer.isPlaceholder
        ? ColorFiltered(colorFilter: filter, child: rawImage)
        : rawImage;

    final innerContent = layer.cornerRadius > 0
        ? ClipRRect(
            borderRadius: BorderRadius.circular(layer.cornerRadius),
            child: filtered,
          )
        : filtered;

    if (!layer.hasFrame) {
      return innerContent;
    }

    return Container(
      padding: EdgeInsets.all(layer.framePadding),
      decoration: BoxDecoration(
        color: Color(layer.frameColorValue),
        borderRadius: layer.cornerRadius > 0
            ? BorderRadius.circular(layer.cornerRadius + layer.framePadding * 0.4)
            : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x28000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: innerContent,
    );
  }
}

class _TextLayerContent extends StatelessWidget {
  const _TextLayerContent({required this.layer});

  final CanvasLayer layer;

  @override
  Widget build(BuildContext context) {
    final align = switch (layer.textAlign) {
      TextAlign.left => Alignment.centerLeft,
      TextAlign.right => Alignment.centerRight,
      _ => Alignment.center,
    };
    final bgColor = layer.textBackgroundValue != null
        ? Color(layer.textBackgroundValue!)
        : null;

    return Container(
      alignment: align,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: bgColor != null
          ? BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            )
          : null,
      child: Text(
        layer.text,
        textAlign: layer.textAlign,
        style: StudioFont.fromKey(layer.fontFamily).resolveStyle(
          fontSize: layer.fontSize,
          height: 1.15,
          isBold: layer.isBold,
          isItalic: layer.isItalic,
          color: Color(layer.textColorValue),
        ),
      ),
    );
  }
}

class _SelectionCornerHandle extends StatelessWidget {
  const _SelectionCornerHandle({
    required this.alignment,
    required this.scale,
    required this.bleed,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final Alignment alignment;
  final double scale;
  final double bleed;
  final VoidCallback onDragStart;
  final ValueChanged<DragUpdateDetails> onDragUpdate;
  final VoidCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    final safeScale = scale.clamp(0.4, 3.0);
    final hitSize = bleed * 2;
    final visualSize = 15 / safeScale;

    return Positioned(
      left: alignment.x < 0 ? 0 : null,
      right: alignment.x > 0 ? 0 : null,
      top: alignment.y < 0 ? 0 : null,
      bottom: alignment.y > 0 ? 0 : null,
      width: hitSize,
      height: hitSize,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (_) => onDragStart(),
        onPanUpdate: onDragUpdate,
        onPanEnd: (_) => onDragEnd(),
        child: Center(
          child: Container(
            width: visualSize,
            height: visualSize,
            decoration: BoxDecoration(
              color: StudioTheme.accent,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 2 / safeScale,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x88000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
