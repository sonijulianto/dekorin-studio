import 'package:material_ui/material_ui.dart';

import '../../../core/studio_theme.dart';

/// Minimalist SCRL-style floating pill top bar overlaid on the matte-black workspace.
class EditorTopBar extends StatelessWidget {
  const EditorTopBar({
    super.key,
    required this.title,
    required this.aspectRatioLabel,
    required this.slideCount,
    required this.zoomScale,
    required this.showGuides,
    required this.canUndo,
    required this.canRedo,
    required this.onUndoTap,
    required this.onRedoTap,
    required this.onDraftsTap,
    required this.onRenameTap,
    required this.onResetZoomTap,
    required this.onToggleGuides,
    required this.onMoreTap,
    required this.onPreviewTap,
    required this.onExportTap,
  });

  final String title;
  final String aspectRatioLabel;
  final int slideCount;
  final double zoomScale;
  final bool showGuides;
  final bool canUndo;
  final bool canRedo;
  final VoidCallback onUndoTap;
  final VoidCallback onRedoTap;
  final VoidCallback onDraftsTap;
  final VoidCallback onRenameTap;
  final VoidCallback onResetZoomTap;
  final VoidCallback onToggleGuides;
  final VoidCallback onMoreTap;
  final VoidCallback onPreviewTap;
  final VoidCallback onExportTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Row(
        children: [
          // Left circular Drafts / Back button
          _CircleGlassButton(
            icon: Icons.chevron_left_rounded,
            iconSize: 26,
            tooltip: 'Draft Project',
            onTap: onDraftsTap,
          ),
          const SizedBox(width: 10),
          // Subtle project title & ratio indicator
          Expanded(
            child: GestureDetector(
              onTap: onRenameTap,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: StudioTheme.textPrimary,
                    ),
                  ),
                  Text(
                    '$aspectRatioLabel · $slideCount slide',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: StudioTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Center floating capsule: Undo | Redo | •••
          Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: StudioTheme.pillBg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: StudioTheme.pillBorder, width: 0.7),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CapsuleIconButton(
                  icon: Icons.undo_rounded,
                  tooltip: 'Undo',
                  onTap: canUndo ? onUndoTap : null,
                ),
                _CapsuleIconButton(
                  icon: Icons.redo_rounded,
                  tooltip: 'Redo',
                  onTap: canRedo ? onRedoTap : null,
                ),
                _CapsuleIconButton(
                  icon: Icons.more_horiz_rounded,
                  tooltip: 'Pengaturan Canvas',
                  onTap: onMoreTap,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Right circular Share / Export button
          _CircleGlassButton(
            icon: Icons.ios_share_rounded,
            iconSize: 20,
            tooltip: 'Export HD',
            onTap: onExportTap,
          ),
        ],
      ),
    );
  }
}

class _CircleGlassButton extends StatelessWidget {
  const _CircleGlassButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconSize = 22,
  });

  final IconData icon;
  final double iconSize;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: StudioTheme.pillBg,
        shape: const CircleBorder(
          side: BorderSide(color: StudioTheme.pillBorder, width: 0.7),
        ),
        elevation: 6,
        shadowColor: Colors.black54,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, size: iconSize, color: StudioTheme.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _CapsuleIconButton extends StatelessWidget {
  const _CapsuleIconButton({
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
          width: 38,
          height: 36,
          child: Icon(
            icon,
            size: 20,
            color: enabled
                ? StudioTheme.textPrimary
                : StudioTheme.textSecondary.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}
