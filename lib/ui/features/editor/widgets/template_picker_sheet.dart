import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/carousel_template.dart';
import '../../../core/studio_theme.dart';

/// Modal bottom sheet allowing users to apply a starter carousel template.
class TemplatePickerSheet extends StatelessWidget {
  const TemplatePickerSheet({super.key, required this.onTemplateSelected});

  final ValueChanged<CarouselTemplate> onTemplateSelected;

  @override
  Widget build(BuildContext context) {
    final presets = CarouselTemplate.presets;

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
                  Icons.auto_awesome_mosaic_rounded,
                  size: 19,
                  color: StudioTheme.accent,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Template Carousel',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: StudioTheme.textPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '(${presets.length})',
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: StudioTheme.textSecondary,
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
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.62,
              ),
              child: GridView.builder(
                shrinkWrap: true,
                itemCount: presets.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.12,
                ),
                itemBuilder: (context, index) {
                  final template = presets[index];
                  return _TemplateCard(
                    template: template,
                    onTap: () {
                      onTemplateSelected(template);
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template, required this.onTap});

  final CarouselTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = Color(template.backgroundColorValue);
    final accentColor = Color(template.accentColorValue);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: StudioTheme.surfaceBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: StudioTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: StudioTheme.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: List.generate(template.slideCount, (slideIdx) {
                      final sampleAssets = template.layers
                          .where((l) => l.isAssetImage)
                          .map((l) => l.assetPath)
                          .toList();
                      final hasSamples = sampleAssets.isNotEmpty;
                      return Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            border: slideIdx > 0
                                ? Border(
                                    left: BorderSide(
                                      color: accentColor.withValues(alpha: 0.2),
                                      width: 1,
                                    ),
                                  )
                                : null,
                          ),
                          child: hasSamples
                              ? _MiniPolaroidPreview(
                                  seed: slideIdx,
                                  sampleAssets: sampleAssets,
                                )
                              : slideIdx == 0
                              ? Center(
                                  child: Container(
                                    width: 24,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: accentColor,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              template.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: StudioTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              '${template.aspectRatio.label} · ${template.description}',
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
    );
  }
}

class _MiniPolaroidPreview extends StatelessWidget {
  const _MiniPolaroidPreview({
    required this.seed,
    required this.sampleAssets,
  });

  final int seed;
  final List<String> sampleAssets;

  @override
  Widget build(BuildContext context) {
    final tiltA = seed.isEven ? -0.08 : 0.07;
    final tiltB = seed.isEven ? 0.06 : -0.07;
    final assetA = sampleAssets[(seed * 2) % sampleAssets.length];
    final assetB = sampleAssets[(seed * 2 + 1) % sampleAssets.length];

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform.rotate(
            angle: tiltA,
            child: Container(
              height: 24,
              width: 20,
              padding: const EdgeInsets.all(1.5),
              color: Colors.white,
              child: Image.asset(assetA, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 4),
          Transform.rotate(
            angle: tiltB,
            child: Container(
              height: 20,
              width: 24,
              padding: const EdgeInsets.all(1.5),
              color: Colors.white,
              child: Image.asset(assetB, fit: BoxFit.cover),
            ),
          ),
        ],
      ),
    );
  }
}
