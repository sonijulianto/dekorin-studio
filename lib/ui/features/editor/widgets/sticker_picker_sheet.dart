import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/studio_decor.dart';
import '../../../core/studio_theme.dart';
import 'sticker_painter.dart';

/// Modal bottom sheet displaying scrapbook washi tapes and pure-vector stickers.
class StickerPickerSheet extends StatelessWidget {
  const StickerPickerSheet({super.key, required this.onStickerSelected});

  final ValueChanged<StudioSticker> onStickerSelected;

  @override
  Widget build(BuildContext context) {
    const items = StudioSticker.values;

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
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 19,
                  color: StudioTheme.accent,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Stiker & Washi Tape',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: StudioTheme.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.08,
              ),
              itemBuilder: (context, index) {
                final sticker = items[index];
                return InkWell(
                  onTap: () {
                    onStickerSelected(sticker);
                    Navigator.of(context).pop();
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: StudioTheme.surfaceBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: StudioTheme.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Center(
                            child: AspectRatio(
                              aspectRatio:
                                  sticker.defaultWidth / sticker.defaultHeight,
                              child: CustomPaint(
                                painter: StickerPainter(sticker: sticker),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          sticker.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: StudioTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
