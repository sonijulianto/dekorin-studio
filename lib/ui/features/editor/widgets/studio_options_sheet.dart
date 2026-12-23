import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/canvas_aspect_ratio.dart';
import '../../../../domain/models/carousel_project.dart';
import '../../../core/studio_theme.dart';
import '../view_models/editor_view_model.dart';
import 'background_pattern_painter.dart';

/// Bottom sheet housing canvas settings (ratio, slides, background, guides, preview, rename).
class StudioOptionsSheet extends StatelessWidget {
  const StudioOptionsSheet({
    super.key,
    required this.viewModel,
    required this.onAspectRatioChanged,
    required this.onAddSlide,
    required this.onRemoveSlide,
    required this.onPreviewTap,
    required this.onResetZoomTap,
    required this.onRenameTap,
    required this.onDraftsTap,
    this.onPublishTap,
  });

  final EditorViewModel viewModel;
  final ValueChanged<CanvasAspectRatio> onAspectRatioChanged;
  final VoidCallback onAddSlide;
  final VoidCallback onRemoveSlide;
  final VoidCallback onPreviewTap;
  final VoidCallback onResetZoomTap;
  final VoidCallback onRenameTap;
  final VoidCallback onDraftsTap;
  final VoidCallback? onPublishTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final project = viewModel.project;

        return SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            decoration: const BoxDecoration(
              color: StudioTheme.panelBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              border: Border(top: BorderSide(color: StudioTheme.border)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: StudioTheme.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Row(
                  children: [
                    const Text(
                      'Pengaturan Canvas',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: StudioTheme.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${(viewModel.zoomScale * 100).round()}%',
                      style: const TextStyle(
                        fontSize: 12,
                        color: StudioTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Ratio & Slide Stepper
                Row(
                  children: [
                    ...CanvasAspectRatio.values.map((ratio) {
                      final isSelected = project.aspectRatio == ratio;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          onTap: () => onAspectRatioChanged(ratio),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? StudioTheme.accent
                                  : StudioTheme.surfaceBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? StudioTheme.accent
                                    : StudioTheme.border,
                              ),
                            ),
                            child: Text(
                              ratio.label,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? const Color(0xFF181410)
                                    : StudioTheme.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: StudioTheme.surfaceBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: StudioTheme.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: viewModel.canRemoveSlide
                                ? onRemoveSlide
                                : null,
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                              minWidth: 30,
                              minHeight: 30,
                            ),
                            icon: const Icon(Icons.remove_rounded, size: 17),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              '${project.slideCount}/${CarouselProject.maxSlides}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: StudioTheme.textPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: viewModel.canAddSlide
                                ? onAddSlide
                                : null,
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                              minWidth: 30,
                              minHeight: 30,
                            ),
                            icon: const Icon(Icons.add_rounded, size: 17),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Background color swatches
                const Text(
                  'Warna Background',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: StudioTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 32,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: EditorViewModel.backgroundSwatches.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 9),
                    itemBuilder: (context, index) {
                      final colorValue =
                          EditorViewModel.backgroundSwatches[index];
                      final isSelected =
                          project.backgroundColorValue == colorValue;
                      return GestureDetector(
                        onTap: () => viewModel.setBackgroundColor(colorValue),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          width: 30,
                          height: 30,
                          padding: const EdgeInsets.all(2.5),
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
                              color: Color(colorValue),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                // Background gradient presets
                const Text(
                  'Gradient Seamless',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: StudioTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 30,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: StudioBackgroundGradient.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final grad = StudioBackgroundGradient.values[index];
                      final isSelected =
                          project.backgroundGradientKey == grad.keyName;
                      return InkWell(
                        onTap: () =>
                            viewModel.setBackgroundGradient(grad.keyName),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: grad == StudioBackgroundGradient.none
                                ? StudioTheme.surfaceBg
                                : null,
                            gradient: grad != StudioBackgroundGradient.none
                                ? LinearGradient(
                                    colors: [
                                      Color(grad.startColor),
                                      Color(grad.endColor),
                                    ],
                                  )
                                : null,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSelected
                                  ? StudioTheme.accent
                                  : StudioTheme.border,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Text(
                            grad.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: grad == StudioBackgroundGradient.none ||
                                      grad ==
                                          StudioBackgroundGradient
                                              .midnightDusk ||
                                      grad ==
                                          StudioBackgroundGradient
                                              .espressoVelvet
                                  ? StudioTheme.textPrimary
                                  : const Color(0xFF181410),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                // Background pattern presets
                const Text(
                  'Motif Background',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: StudioTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: StudioBackgroundPattern.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final pat = StudioBackgroundPattern.values[index];
                      final isSelected =
                          project.backgroundPatternKey == pat.keyName;
                      return InkWell(
                        onTap: () =>
                            viewModel.setBackgroundPattern(pat.keyName),
                        borderRadius: BorderRadius.circular(999),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 74,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: pat == StudioBackgroundPattern.none
                                  ? StudioTheme.surfaceBg
                                  : Color(pat.baseColor),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: isSelected
                                    ? StudioTheme.accent
                                    : StudioTheme.border,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              alignment: Alignment.center,
                              children: [
                                if (pat != StudioBackgroundPattern.none)
                                  CustomPaint(
                                    painter: BackgroundPatternPainter(
                                      pattern: pat,
                                      scale: 0.35,
                                    ),
                                  ),
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0x88000000),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      pat.label,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                // Per-slide duplicate / delete strip
                const Text(
                  'Kelola Slide (Duplikat / Hapus)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: StudioTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: project.slideCount,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return Container(
                        padding: const EdgeInsets.only(left: 10, right: 2),
                        decoration: BoxDecoration(
                          color: StudioTheme.surfaceBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: StudioTheme.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Slide ${index + 1}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: StudioTheme.textPrimary,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Duplikat Slide ${index + 1}',
                              visualDensity: VisualDensity.compact,
                              constraints: const BoxConstraints(
                                minWidth: 26,
                                minHeight: 26,
                              ),
                              onPressed: viewModel.canAddSlide
                                  ? () => viewModel.duplicateSlideAt(index)
                                  : null,
                              icon: const Icon(Icons.copy_rounded, size: 14),
                            ),
                            IconButton(
                              tooltip: 'Hapus Slide ${index + 1}',
                              visualDensity: VisualDensity.compact,
                              constraints: const BoxConstraints(
                                minWidth: 26,
                                minHeight: 26,
                              ),
                              color: const Color(0xFFE57373),
                              onPressed: viewModel.canRemoveSlide
                                  ? () => viewModel.removeSlideAt(index)
                                  : null,
                              icon: const Icon(Icons.close_rounded, size: 15),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                // Quick studio action grid
                Row(
                  children: [
                    _QuickOptionTile(
                      icon: Icons.play_circle_outline_rounded,
                      label: 'Preview IG',
                      onTap: () {
                        Navigator.of(context).pop();
                        onPreviewTap();
                      },
                    ),
                    const SizedBox(width: 8),
                    _QuickOptionTile(
                      icon: Icons.grid_on_rounded,
                      label: viewModel.showSlideGuides
                          ? 'Guide: On'
                          : 'Guide: Off',
                      isActive: viewModel.showSlideGuides,
                      onTap: viewModel.toggleSlideGuides,
                    ),
                    const SizedBox(width: 8),
                    _QuickOptionTile(
                      icon: Icons.fit_screen_rounded,
                      label: 'Fit Zoom',
                      onTap: () {
                        Navigator.of(context).pop();
                        onResetZoomTap();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _QuickOptionTile(
                      icon: Icons.edit_outlined,
                      label: 'Ubah Nama',
                      onTap: () {
                        Navigator.of(context).pop();
                        onRenameTap();
                      },
                    ),
                    const SizedBox(width: 8),
                    _QuickOptionTile(
                      icon: Icons.folder_copy_outlined,
                      label: 'Semua Draft',
                      onTap: () {
                        Navigator.of(context).pop();
                        onDraftsTap();
                      },
                    ),
                    if (onPublishTap != null) ...[
                      const SizedBox(width: 8),
                      _QuickOptionTile(
                        icon: Icons.cloud_upload_outlined,
                        label: 'Publish',
                        isActive: true,
                        onTap: () {
                          Navigator.of(context).pop();
                          onPublishTap!();
                        },
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickOptionTile extends StatelessWidget {
  const _QuickOptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
          decoration: BoxDecoration(
            color: isActive ? StudioTheme.accentSoft : StudioTheme.surfaceBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive ? StudioTheme.accent : StudioTheme.border,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 19,
                color: isActive
                    ? StudioTheme.accent
                    : StudioTheme.textPrimary,
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: isActive
                      ? StudioTheme.accent
                      : StudioTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
