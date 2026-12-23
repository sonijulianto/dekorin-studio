import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/carousel_project.dart';
import '../../../core/studio_theme.dart';
import '../view_models/editor_view_model.dart';

/// Modal bottom sheet displaying saved local drafts and actions to create, open, or delete them.
class DraftsSheet extends StatelessWidget {
  const DraftsSheet({
    super.key,
    required this.viewModel,
    required this.onProjectOpened,
  });

  final EditorViewModel viewModel;
  final VoidCallback onProjectOpened;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final drafts = viewModel.drafts;
        final currentId = viewModel.project.id;

        return SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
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
                    const Icon(
                      Icons.folder_copy_rounded,
                      size: 19,
                      color: StudioTheme.accent,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Draft Project',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: StudioTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '(${drafts.length})',
                      style: const TextStyle(
                        fontSize: 14,
                        color: StudioTheme.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () async {
                        await viewModel.createNewDraft();
                        if (!context.mounted) return;
                        onProjectOpened();
                        Navigator.of(context).pop();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: StudioTheme.accent,
                        foregroundColor: const Color(0xFF181410),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text(
                        'Baru',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (drafts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Text(
                      'Belum ada draft tersimpan.',
                      style: TextStyle(color: StudioTheme.textSecondary),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: drafts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final draft = drafts[index];
                        final isCurrent = draft.id == currentId;
                        return _DraftTile(
                          draft: draft,
                          isCurrent: isCurrent,
                          onOpen: () async {
                            if (!isCurrent) {
                              await viewModel.saveCurrentDraft();
                              viewModel.loadProject(draft);
                              onProjectOpened();
                            }
                            if (!context.mounted) return;
                            Navigator.of(context).pop();
                          },
                          onDelete: () => viewModel.deleteDraft(draft.id),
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

class _DraftTile extends StatelessWidget {
  const _DraftTile({
    required this.draft,
    required this.isCurrent,
    required this.onOpen,
    required this.onDelete,
  });

  final CarouselProject draft;
  final bool isCurrent;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isCurrent ? StudioTheme.accentSoft : StudioTheme.surfaceBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCurrent ? StudioTheme.accent : StudioTheme.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 36,
              decoration: BoxDecoration(
                color: Color(draft.backgroundColorValue),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: StudioTheme.border),
              ),
              child: Row(
                children: List.generate(draft.slideCount.clamp(1, 5), (i) {
                  return Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: i > 0
                            ? const Border(
                                left: BorderSide(
                                  color: Color(0x33000000),
                                  width: 0.75,
                                ),
                              )
                            : null,
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          draft.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: StudioTheme.textPrimary,
                          ),
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: StudioTheme.accent,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Text(
                            'Aktif',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF181410),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${draft.aspectRatio.label} · ${draft.slideCount} slide · ${draft.layers.length} layer',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: StudioTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Hapus draft',
              visualDensity: VisualDensity.compact,
              color: const Color(0xFFE57373),
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}
