import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/canvas_aspect_ratio.dart';
import '../../../../domain/models/canvas_layer.dart';
import '../../../../domain/models/carousel_project.dart';
import '../../../../domain/models/studio_decor.dart';
import '../../../../domain/models/studio_font.dart';
import '../../../core/studio_theme.dart';
import '../view_models/editor_view_model.dart';

/// Floating SCRL-style glassmorphic bottom dock (and contextual editor bar when a layer is selected).
class EditorBottomToolbar extends StatelessWidget {
  const EditorBottomToolbar({
    super.key,
    required this.project,
    required this.activeSlideIndex,
    required this.selectedLayer,
    required this.selectedLayerIndex,
    required this.canAddSlide,
    required this.canRemoveSlide,
    required this.onAddPhotoTap,
    required this.onAddTextTap,
    required this.onOpenStickersTap,
    required this.onOpenTemplatesTap,
    required this.onOpenLayersTap,
    required this.onPhotoFilterChanged,
    required this.onPhotoCornerRadiusChanged,
    required this.onLayerOpacityChanged,
    this.onFrameColorChanged,
    this.onFramePaddingChanged,
    this.onLayerAspectRatioChanged,
    required this.onEditTextTap,
    required this.onTextFontChanged,
    required this.onTextColorChanged,
    required this.onTextFontSizeChanged,
    required this.onToggleBold,
    required this.onToggleItalic,
    required this.onCycleTextAlign,
    required this.onBringForward,
    required this.onSendBackward,
    required this.onDuplicateLayer,
    required this.onDeleteLayer,
    required this.onDeselectLayer,
    this.onReplacePhotoTap,
    this.onToggleFrameTap,
    required this.onAspectRatioChanged,
    required this.onAddSlide,
    required this.onRemoveSlide,
    required this.onSlideJump,
    required this.onBackgroundColorChanged,
  });

  final CarouselProject project;
  final int activeSlideIndex;
  final CanvasLayer? selectedLayer;
  final int selectedLayerIndex;
  final bool canAddSlide;
  final bool canRemoveSlide;
  final VoidCallback onAddPhotoTap;
  final VoidCallback onAddTextTap;
  final VoidCallback onOpenStickersTap;
  final VoidCallback onOpenTemplatesTap;
  final VoidCallback onOpenLayersTap;
  final ValueChanged<String> onPhotoFilterChanged;
  final ValueChanged<double> onPhotoCornerRadiusChanged;
  final ValueChanged<double> onLayerOpacityChanged;
  final ValueChanged<int>? onFrameColorChanged;
  final ValueChanged<double>? onFramePaddingChanged;
  final ValueChanged<double>? onLayerAspectRatioChanged;
  final VoidCallback onEditTextTap;
  final ValueChanged<String> onTextFontChanged;
  final ValueChanged<int> onTextColorChanged;
  final ValueChanged<double> onTextFontSizeChanged;
  final VoidCallback onToggleBold;
  final VoidCallback onToggleItalic;
  final VoidCallback onCycleTextAlign;
  final VoidCallback onBringForward;
  final VoidCallback onSendBackward;
  final VoidCallback onDuplicateLayer;
  final VoidCallback onDeleteLayer;
  final VoidCallback onDeselectLayer;
  final VoidCallback? onReplacePhotoTap;
  final VoidCallback? onToggleFrameTap;
  final ValueChanged<CanvasAspectRatio> onAspectRatioChanged;
  final VoidCallback onAddSlide;
  final VoidCallback onRemoveSlide;
  final ValueChanged<int> onSlideJump;
  final ValueChanged<int> onBackgroundColorChanged;

  @override
  Widget build(BuildContext context) {
    final activeLayer = selectedLayer;

    if (activeLayer != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: BoxDecoration(
            color: StudioTheme.pillBg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: StudioTheme.pillBorder, width: 0.7),
            boxShadow: const [
              BoxShadow(
                color: Color(0x88000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: _SelectedLayerBar(
            layer: activeLayer,
            canMoveForward: selectedLayerIndex < project.layers.length - 1,
            canMoveBackward: selectedLayerIndex > 0,
            onEditText: onEditTextTap,
            onTextFontChanged: onTextFontChanged,
            onTextColorChanged: onTextColorChanged,
            onPhotoFilterChanged: onPhotoFilterChanged,
            onPhotoCornerRadiusChanged: onPhotoCornerRadiusChanged,
            onLayerOpacityChanged: onLayerOpacityChanged,
            onFrameColorChanged: onFrameColorChanged,
            onFramePaddingChanged: onFramePaddingChanged,
            onLayerAspectRatioChanged: onLayerAspectRatioChanged,
            onTextFontSizeChanged: onTextFontSizeChanged,
            onToggleBold: onToggleBold,
            onToggleItalic: onToggleItalic,
            onCycleTextAlign: onCycleTextAlign,
            onBringForward: onBringForward,
            onSendBackward: onSendBackward,
            onDuplicate: onDuplicateLayer,
            onDelete: onDeleteLayer,
            onDone: onDeselectLayer,
            onOpenLayers: onOpenLayersTap,
            onReplacePhoto: onReplacePhotoTap,
            onToggleFrame: onToggleFrameTap,
          ),
        ),
      );
    }

    // SCRL-style floating capsule dock + detached circular Layers button
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Subtle slide jumper pills floating right above the dock
          SizedBox(
            height: 28,
            child: Center(
              child: ListView.separated(
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                itemCount: project.slideCount,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final isActive = index == activeSlideIndex;
                  return InkWell(
                    onTap: () => onSlideJump(index),
                    borderRadius: BorderRadius.circular(999),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isActive
                            ? StudioTheme.accent
                            : StudioTheme.pillBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isActive
                              ? StudioTheme.accent
                              : StudioTheme.pillBorder,
                          width: 0.7,
                        ),
                      ),
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isActive
                              ? const Color(0xFF181410)
                              : StudioTheme.textSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Main floating capsule pill
              Expanded(
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: StudioTheme.pillBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: StudioTheme.pillBorder,
                      width: 0.8,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x88000000),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _DockItem(
                        icon: Icons.image_outlined,
                        tooltip: 'Foto',
                        onTap: onAddPhotoTap,
                      ),
                      _DockItem(
                        icon: Icons.text_fields_rounded,
                        tooltip: 'Teks',
                        onTap: onAddTextTap,
                      ),
                      _DockItem(
                        icon: Icons.auto_awesome_outlined,
                        tooltip: 'Stiker',
                        onTap: onOpenStickersTap,
                      ),
                      _DockItem(
                        icon: Icons.copy_all_rounded,
                        tooltip: 'Template',
                        onTap: onOpenTemplatesTap,
                      ),
                      _DockItem(
                        icon: Icons.add_rounded,
                        tooltip: 'Tambah slide',
                        onTap: canAddSlide ? onAddSlide : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Detached circular Layers button (matching SCRL)
              Tooltip(
                message: 'Layer (${project.layers.length})',
                child: Material(
                  color: StudioTheme.pillBg,
                  shape: const CircleBorder(
                    side: BorderSide(color: StudioTheme.pillBorder, width: 0.8),
                  ),
                  elevation: 10,
                  shadowColor: Colors.black87,
                  child: InkWell(
                    onTap: onOpenLayersTap,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 54,
                      height: 54,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(
                            Icons.layers_rounded,
                            size: 24,
                            color: StudioTheme.textPrimary,
                          ),
                          if (project.layers.isNotEmpty)
                            Positioned(
                              top: 9,
                              right: 9,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: StudioTheme.accent,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  '${project.layers.length}',
                                  style: const TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF181410),
                                  ),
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
        ],
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          width: 48,
          height: 44,
          child: Icon(
            icon,
            size: 23,
            color: enabled
                ? StudioTheme.textPrimary
                : StudioTheme.textSecondary.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}

class _SelectedLayerBar extends StatelessWidget {
  const _SelectedLayerBar({
    required this.layer,
    required this.canMoveForward,
    required this.canMoveBackward,
    required this.onEditText,
    required this.onTextFontChanged,
    required this.onTextColorChanged,
    required this.onPhotoFilterChanged,
    required this.onPhotoCornerRadiusChanged,
    required this.onLayerOpacityChanged,
    this.onFrameColorChanged,
    this.onFramePaddingChanged,
    this.onLayerAspectRatioChanged,
    required this.onTextFontSizeChanged,
    required this.onToggleBold,
    required this.onToggleItalic,
    required this.onCycleTextAlign,
    required this.onBringForward,
    required this.onSendBackward,
    required this.onDuplicate,
    required this.onDelete,
    required this.onDone,
    required this.onOpenLayers,
    this.onReplacePhoto,
    this.onToggleFrame,
  });

  final CanvasLayer layer;
  final bool canMoveForward;
  final bool canMoveBackward;
  final VoidCallback onEditText;
  final ValueChanged<String> onTextFontChanged;
  final ValueChanged<int> onTextColorChanged;
  final ValueChanged<String> onPhotoFilterChanged;
  final ValueChanged<double> onPhotoCornerRadiusChanged;
  final ValueChanged<double> onLayerOpacityChanged;
  final ValueChanged<int>? onFrameColorChanged;
  final ValueChanged<double>? onFramePaddingChanged;
  final ValueChanged<double>? onLayerAspectRatioChanged;
  final ValueChanged<double> onTextFontSizeChanged;
  final VoidCallback onToggleBold;
  final VoidCallback onToggleItalic;
  final VoidCallback onCycleTextAlign;
  final VoidCallback onBringForward;
  final VoidCallback onSendBackward;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;
  final VoidCallback onDone;
  final VoidCallback onOpenLayers;
  final VoidCallback? onReplacePhoto;
  final VoidCallback? onToggleFrame;

  @override
  Widget build(BuildContext context) {
    final alignIcon = switch (layer.textAlign) {
      TextAlign.left => Icons.format_align_left_rounded,
      TextAlign.right => Icons.format_align_right_rounded,
      _ => Icons.format_align_center_rounded,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              layer.isText
                  ? Icons.text_fields_rounded
                  : layer.isSticker
                  ? Icons.auto_awesome_rounded
                  : Icons.photo_outlined,
              size: 16,
              color: StudioTheme.accent,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                layer.isText
                    ? '${layer.label} · ${layer.fontSize.round()}pt'
                    : '${layer.label} · ${(layer.scale * 100).round()}%',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: StudioTheme.textPrimary,
                ),
              ),
            ),
            if (layer.isText)
              TextButton.icon(
                onPressed: onEditText,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: StudioTheme.textPrimary,
                ),
                icon: const Icon(Icons.edit_rounded, size: 15),
                label: const Text('Edit'),
              ),
            if (layer.isPhoto && onToggleFrame != null)
              TextButton.icon(
                onPressed: onToggleFrame,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: layer.hasFrame
                      ? StudioTheme.accent
                      : StudioTheme.textSecondary,
                ),
                icon: const Icon(Icons.crop_portrait_rounded, size: 15),
                label: const Text('Frame'),
              ),
            if (layer.isPhoto && onReplacePhoto != null)
              TextButton.icon(
                onPressed: onReplacePhoto,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: StudioTheme.textPrimary,
                ),
                icon: const Icon(Icons.photo_library_outlined, size: 15),
                label: Text(layer.isPlaceholder ? 'Isi' : 'Ganti'),
              ),
            TextButton(
              onPressed: onDone,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                foregroundColor: StudioTheme.accent,
              ),
              child: const Text('Selesai'),
            ),
          ],
        ),
        if (layer.isText) ...[
          const SizedBox(height: 6),
          SizedBox(
            height: 30,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: StudioFont.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final font = StudioFont.values[index];
                final isSelected = layer.fontFamily == font.keyName;
                return InkWell(
                  onTap: () => onTextFontChanged(font.keyName),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? StudioTheme.accentSoft
                          : StudioTheme.surfaceBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? StudioTheme.accent
                            : StudioTheme.border,
                      ),
                    ),
                    child: Text(
                      font.label,
                      style: font.resolveStyle(
                        fontSize: 12.5,
                        color: isSelected
                            ? StudioTheme.accent
                            : StudioTheme.textPrimary,
                        isBold: false,
                        isItalic: false,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _StyleToggleButton(
                icon: Icons.text_decrease_rounded,
                isActive: false,
                tooltip: 'Perkecil teks',
                onTap: () => onTextFontSizeChanged(layer.fontSize - 2),
              ),
              const SizedBox(width: 4),
              _StyleToggleButton(
                icon: Icons.text_increase_rounded,
                isActive: false,
                tooltip: 'Perbesar teks',
                onTap: () => onTextFontSizeChanged(layer.fontSize + 2),
              ),
              const SizedBox(width: 4),
              _StyleToggleButton(
                icon: Icons.format_bold_rounded,
                isActive: layer.isBold,
                tooltip: 'Tebal',
                onTap: onToggleBold,
              ),
              const SizedBox(width: 4),
              _StyleToggleButton(
                icon: Icons.format_italic_rounded,
                isActive: layer.isItalic,
                tooltip: 'Miring',
                onTap: onToggleItalic,
              ),
              const SizedBox(width: 4),
              _StyleToggleButton(
                icon: alignIcon,
                isActive: false,
                tooltip: 'Perataan teks',
                onTap: onCycleTextAlign,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 26,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: EditorViewModel.textColorSwatches.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final colorVal = EditorViewModel.textColorSwatches[index];
                      final isSelected = layer.textColorValue == colorVal;
                      return GestureDetector(
                        onTap: () => onTextColorChanged(colorVal),
                        child: Container(
                          width: 24,
                          height: 24,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? StudioTheme.accent
                                  : StudioTheme.border,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color(colorVal),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
        if (layer.isPhoto && layer.hasFrame && onFrameColorChanged != null) ...[
          const SizedBox(height: 6),
          SizedBox(
            height: 24,
            child: Row(
              children: [
                const Text(
                  'Frame',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: StudioTheme.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: EditorViewModel.frameColorSwatches.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 7),
                    itemBuilder: (context, index) {
                      final colorVal =
                          EditorViewModel.frameColorSwatches[index];
                      final isSelected = layer.frameColorValue == colorVal;
                      return GestureDetector(
                        onTap: () => onFrameColorChanged!(colorVal),
                        child: Container(
                          width: 22,
                          height: 22,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? StudioTheme.accent
                                  : StudioTheme.border,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color(colorVal),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          if (onFramePaddingChanged != null)
            Row(
              children: [
                const Text(
                  'Tebal',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: StudioTheme.textSecondary,
                  ),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 2.5,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 6,
                      ),
                    ),
                    child: Slider(
                      value: layer.framePadding.clamp(2.0, 28.0),
                      min: 2,
                      max: 28,
                      activeColor: StudioTheme.accent,
                      onChanged: onFramePaddingChanged,
                    ),
                  ),
                ),
                Text(
                  '${layer.framePadding.round()}px',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: StudioTheme.textSecondary,
                  ),
                ),
              ],
            ),
        ],
        if (layer.isPhoto && onLayerAspectRatioChanged != null) ...[
          const SizedBox(height: 4),
          SizedBox(
            height: 26,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                ('1:1', 1.0),
                ('4:5', 4 / 5),
                ('3:4', 3 / 4),
                ('4:3', 4 / 3),
                ('16:9', 16 / 9),
              ].map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    onTap: () => onLayerAspectRatioChanged!(entry.$2),
                    borderRadius: BorderRadius.circular(7),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: StudioTheme.surfaceBg,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: StudioTheme.border),
                      ),
                      child: Text(
                        entry.$1,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: StudioTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        if (layer.isPhoto && !layer.isPlaceholder) ...[
          const SizedBox(height: 6),
          SizedBox(
            height: 28,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: StudioPhotoFilter.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final filter = StudioPhotoFilter.values[index];
                final isSelected = layer.filterKey == filter.keyName;
                return InkWell(
                  onTap: () => onPhotoFilterChanged(filter.keyName),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? StudioTheme.accentSoft
                          : StudioTheme.surfaceBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? StudioTheme.accent
                            : StudioTheme.border,
                      ),
                    ),
                    child: Text(
                      filter.label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? StudioTheme.accent
                            : StudioTheme.textPrimary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              const Text(
                'Radius',
                style: TextStyle(
                  fontSize: 10.5,
                  color: StudioTheme.textSecondary,
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2.5,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                  ),
                  child: Slider(
                    value: layer.cornerRadius.clamp(0.0, 36.0),
                    min: 0,
                    max: 36,
                    activeColor: StudioTheme.accent,
                    onChanged: onPhotoCornerRadiusChanged,
                  ),
                ),
              ),
              const Text(
                'Opacity',
                style: TextStyle(
                  fontSize: 10.5,
                  color: StudioTheme.textSecondary,
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2.5,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                  ),
                  child: Slider(
                    value: layer.opacity.clamp(0.1, 1.0),
                    min: 0.1,
                    max: 1.0,
                    activeColor: StudioTheme.accent,
                    onChanged: onLayerOpacityChanged,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (layer.isSticker) ...[
          Row(
            children: [
              const Text(
                'Opacity',
                style: TextStyle(
                  fontSize: 11,
                  color: StudioTheme.textSecondary,
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2.5,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                  ),
                  child: Slider(
                    value: layer.opacity.clamp(0.1, 1.0),
                    min: 0.1,
                    max: 1.0,
                    activeColor: StudioTheme.accent,
                    onChanged: onLayerOpacityChanged,
                  ),
                ),
              ),
              Text(
                '${(layer.opacity * 100).round()}%',
                style: const TextStyle(
                  fontSize: 11,
                  color: StudioTheme.textSecondary,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _LayerActionButton(
              icon: Icons.flip_to_front_rounded,
              label: 'Maju',
              onTap: canMoveForward ? onBringForward : null,
            ),
            _LayerActionButton(
              icon: Icons.flip_to_back_rounded,
              label: 'Mundur',
              onTap: canMoveBackward ? onSendBackward : null,
            ),
            _LayerActionButton(
              icon: Icons.layers_rounded,
              label: 'Layer',
              onTap: onOpenLayers,
            ),
            _LayerActionButton(
              icon: Icons.copy_rounded,
              label: 'Duplikat',
              onTap: onDuplicate,
            ),
            _LayerActionButton(
              icon: Icons.delete_outline_rounded,
              label: 'Hapus',
              color: const Color(0xFFE57373),
              onTap: onDelete,
            ),
          ],
        ),
      ],
    );
  }
}

class _StyleToggleButton extends StatelessWidget {
  const _StyleToggleButton({
    required this.icon,
    required this.isActive,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final bool isActive;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: isActive ? StudioTheme.accentSoft : StudioTheme.surfaceBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isActive ? StudioTheme.accent : StudioTheme.border,
            ),
          ),
          child: Icon(
            icon,
            size: 16,
            color: isActive ? StudioTheme.accent : StudioTheme.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _LayerActionButton extends StatelessWidget {
  const _LayerActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final resolvedColor = enabled
        ? (color ?? StudioTheme.textPrimary)
        : StudioTheme.textSecondary.withValues(alpha: 0.4);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 19, color: resolvedColor),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                  color: resolvedColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
