import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/canvas_layer.dart';
import '../../../../domain/models/studio_decor.dart';
import '../../../core/studio_theme.dart';
import '../view_models/editor_view_model.dart';
import 'sticker_painter.dart';

/// Modal bottom sheet displaying canvas layers ordered top-to-bottom.
class LayerListSheet extends StatelessWidget {
  const LayerListSheet({super.key, required this.viewModel});

  final EditorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final layers = viewModel.layers.reversed.toList();

        return SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: StudioTheme.panelBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(top: BorderSide(color: StudioTheme.border)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: StudioTheme.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Row(
                  children: [
                    const Text(
                      'Layer',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: StudioTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${layers.length})',
                      style: const TextStyle(
                        fontSize: 14,
                        color: StudioTheme.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Selesai'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (layers.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Column(
                      children: [
                        Icon(
                          Icons.layers_clear_rounded,
                          size: 36,
                          color: StudioTheme.textSecondary,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Belum ada foto di canvas',
                          style: TextStyle(color: StudioTheme.textSecondary),
                        ),
                      ],
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: layers.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, visualIndex) {
                        final layer = layers[visualIndex];
                        final isSelected =
                            layer.id == viewModel.selectedLayerId;
                        final isTop = visualIndex == 0;
                        final isBottom = visualIndex == layers.length - 1;

                        return _LayerTile(
                          layer: layer,
                          isSelected: isSelected,
                          canMoveUp: !isTop,
                          canMoveDown: !isBottom,
                          onSelect: () => viewModel.selectLayer(layer.id),
                          onToggleHidden: () =>
                              viewModel.toggleLayerHidden(layer.id),
                          onToggleLocked: () =>
                              viewModel.toggleLayerLocked(layer.id),
                          onMoveUp: () => viewModel.bringLayerForward(layer.id),
                          onMoveDown: () =>
                              viewModel.sendLayerBackward(layer.id),
                          onDelete: () => viewModel.removeLayer(layer.id),
                        );
                      },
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

class _LayerTile extends StatelessWidget {
  const _LayerTile({
    required this.layer,
    required this.isSelected,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onSelect,
    required this.onToggleHidden,
    required this.onToggleLocked,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onDelete,
  });

  final CanvasLayer layer;
  final bool isSelected;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onSelect;
  final VoidCallback onToggleHidden;
  final VoidCallback onToggleLocked;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: layer.isHidden ? 0.52 : 1.0,
      child: InkWell(
        onTap: layer.isLocked || layer.isHidden ? null : onSelect,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? StudioTheme.accentSoft : StudioTheme.surfaceBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? StudioTheme.accent : StudioTheme.border,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 42,
                height: 42,
                child: layer.isText
                    ? ColoredBox(
                        color: StudioTheme.panelBg,
                        child: Center(
                          child: Icon(
                            Icons.text_fields_rounded,
                            size: 20,
                            color: Color(layer.textColorValue) ==
                                    const Color(0xFF1A1B1E)
                                ? StudioTheme.accent
                                : Color(layer.textColorValue),
                          ),
                        ),
                      )
                    : layer.isSticker
                    ? ColoredBox(
                        color: StudioTheme.panelBg,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: CustomPaint(
                            painter: StickerPainter(
                              sticker: StudioSticker.fromKey(layer.stickerKey),
                            ),
                          ),
                        ),
                      )
                    : layer.isPlaceholder
                    ? const ColoredBox(
                        color: Color(0xFFD5D4D8),
                        child: Center(
                          child: Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 18,
                            color: Color(0xFF3C3C42),
                          ),
                        ),
                      )
                    : layer.isAssetImage
                    ? Image.asset(
                        layer.assetPath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const ColoredBox(
                          color: StudioTheme.panelBg,
                          child: Icon(
                            Icons.image_rounded,
                            size: 18,
                            color: StudioTheme.textSecondary,
                          ),
                        ),
                      )
                    : Image.file(
                        File(layer.imagePath),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const ColoredBox(
                          color: StudioTheme.panelBg,
                          child: Icon(
                            Icons.image_rounded,
                            size: 18,
                            color: StudioTheme.textSecondary,
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    layer.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: StudioTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'Skala ${(layer.scale * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: StudioTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: layer.isHidden ? 'Tampilkan layer' : 'Sembunyikan layer',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
              color: layer.isHidden
                  ? StudioTheme.accent
                  : StudioTheme.textSecondary,
              onPressed: onToggleHidden,
              icon: Icon(
                layer.isHidden
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_outlined,
                size: 17,
              ),
            ),
            IconButton(
              tooltip: layer.isLocked ? 'Buka kunci layer' : 'Kunci layer',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
              color: layer.isLocked
                  ? StudioTheme.accent
                  : StudioTheme.textSecondary,
              onPressed: onToggleLocked,
              icon: Icon(
                layer.isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
                size: 17,
              ),
            ),
            IconButton(
              tooltip: 'Naikkan layer',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 30),
              onPressed: canMoveUp ? onMoveUp : null,
              icon: const Icon(Icons.arrow_upward_rounded, size: 17),
            ),
            IconButton(
              tooltip: 'Turunkan layer',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 30),
              onPressed: canMoveDown ? onMoveDown : null,
              icon: const Icon(Icons.arrow_downward_rounded, size: 17),
            ),
            IconButton(
              tooltip: 'Hapus layer',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 30),
              color: const Color(0xFFE57373),
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded, size: 17),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
