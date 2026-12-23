import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../data/services/carousel_export_service.dart';
import '../../../../domain/models/canvas_aspect_ratio.dart';
import '../../../../domain/models/carousel_project.dart';
import '../../../../domain/models/carousel_template.dart';
import '../../../core/studio_theme.dart';

/// SCRL-style template preview screen with swipeable sample slides and metadata chips.
class TemplatePreviewScreen extends StatefulWidget {
  const TemplatePreviewScreen({
    super.key,
    required this.template,
    required this.onUseTemplate,
    this.exportService,
  });

  final CarouselTemplate template;
  final ValueChanged<CarouselTemplate> onUseTemplate;
  final CarouselExportService? exportService;

  @override
  State<TemplatePreviewScreen> createState() => _TemplatePreviewScreenState();
}

class _TemplatePreviewScreenState extends State<TemplatePreviewScreen> {
  final PageController _pageController = PageController(viewportFraction: 0.90);
  late final CarouselExportService _exportService;
  late CarouselTemplate _activeTemplate;

  List<Uint8List>? _slides;
  bool _isRendering = true;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _exportService = widget.exportService ?? CarouselExportService();
    _activeTemplate = widget.template;
    _renderSampleSlides();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _renderSampleSlides() async {
    setState(() {
      _isRendering = true;
      _currentPage = 0;
    });

    final previewProject = CarouselProject(
      id: 'preview-${_activeTemplate.id}',
      title: _activeTemplate.name,
      aspectRatio: _activeTemplate.aspectRatio,
      slideCount: _activeTemplate.slideCount,
      backgroundColorValue: _activeTemplate.backgroundColorValue,
      backgroundGradientKey: _activeTemplate.backgroundGradientKey,
      backgroundPatternKey: _activeTemplate.backgroundPatternKey,
      layers: _activeTemplate.layers,
    );

    try {
      final rendered = await _exportService.renderSlides(previewProject);
      if (!mounted) return;
      setState(() {
        _slides = rendered;
        _isRendering = false;
      });
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _slides = const [];
        _isRendering = false;
      });
    }
  }

  void _switchTemplate(CarouselTemplate next) {
    if (next.id == _activeTemplate.id) return;
    setState(() => _activeTemplate = next);
    _renderSampleSlides();
  }

  String _ratioLabel(CanvasAspectRatio ratio) {
    return switch (ratio) {
      CanvasAspectRatio.portrait4x5 => 'Potret',
      CanvasAspectRatio.square1x1 => 'Persegi',
      CanvasAspectRatio.story9x16 => 'Story',
    };
  }

  @override
  Widget build(BuildContext context) {
    final template = _activeTemplate;
    final slides = _slides;
    final similarTemplates = CarouselTemplate.presets
        .where((t) => t.id != template.id)
        .toList()
      ..sort((a, b) {
        final aMatch = a.category == template.category ? 0 : 1;
        final bMatch = b.category == template.category ? 0 : 1;
        return aMatch.compareTo(bMatch);
      });

    return Scaffold(
      backgroundColor: StudioTheme.workspaceBg,
      body: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                // Top header: circular back button + centered "Template" title
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                    child: SizedBox(
                      height: 44,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Material(
                              color: StudioTheme.pillBg,
                              shape: const CircleBorder(
                                side: BorderSide(
                                  color: StudioTheme.pillBorder,
                                  width: 0.7,
                                ),
                              ),
                              child: InkWell(
                                onTap: () => Navigator.of(context).pop(),
                                customBorder: const CircleBorder(),
                                child: const SizedBox(
                                  width: 42,
                                  height: 42,
                                  child: Icon(
                                    Icons.chevron_left_rounded,
                                    size: 26,
                                    color: StudioTheme.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Text(
                            'Template',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: StudioTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Large swipeable carousel preview card with adjacent slide peek
                SliverToBoxAdapter(
                  child: AspectRatio(
                    aspectRatio: template.aspectRatio.ratio == 9 / 16
                        ? 0.72
                        : (template.aspectRatio.ratio == 1.0 ? 1.05 : 0.88),
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        if (_isRendering)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 18),
                            decoration: BoxDecoration(
                              color: Color(template.backgroundColorValue),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: StudioTheme.accent,
                              ),
                            ),
                          )
                        else if (slides != null && slides.isNotEmpty)
                          PageView.builder(
                            controller: _pageController,
                            itemCount: slides.length,
                            onPageChanged: (index) =>
                                setState(() => _currentPage = index),
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.memory(
                                    slides[index],
                                    fit: BoxFit.cover,
                                    gaplessPlayback: true,
                                  ),
                                ),
                              );
                            },
                          ),
                        if (!_isRendering && slides != null && slides.length > 1)
                          Positioned(
                            bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0x991C1D22),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(slides.length, (i) {
                                  final isActive = i == _currentPage;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    width: isActive ? 7 : 5.5,
                                    height: isActive ? 7 : 5.5,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isActive
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.4),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // Metadata pill badges: Ratio | Photos | Slides
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetaChip(label: _ratioLabel(template.aspectRatio)),
                        _MetaChip(
                          icon: Icons.photo_outlined,
                          label: '${template.photoCount}',
                        ),
                        _MetaChip(
                          icon: Icons.view_carousel_outlined,
                          label: '${template.slideCount}',
                        ),
                      ],
                    ),
                  ),
                ),
                // Creator / Brand row
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black,
                            border: Border.all(
                              color: StudioTheme.pillBorder,
                              width: 0.8,
                            ),
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/branding/dekorin_logo.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                template.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: StudioTheme.textPrimary,
                                ),
                              ),
                              const Text(
                                '@dekorin.studio',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: StudioTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Section: Template Serupa
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Text(
                      'Template Serupa',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: StudioTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = similarTemplates[index];
                        return _SimilarTemplateCard(
                          template: item,
                          onTap: () => _switchTemplate(item),
                        );
                      },
                      childCount: similarTemplates.length.clamp(0, 6),
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1.0,
                        ),
                  ),
                ),
              ],
            ),
            // Floating bottom white CTA pill: "Gunakan Template"
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onUseTemplate(template);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF121214),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  elevation: 12,
                  shadowColor: Colors.black87,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(
                  template.photoCount > 0
                      ? 'Gunakan Template · Pilih ${template.photoCount} Foto'
                      : 'Gunakan Template',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: StudioTheme.surfaceBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: StudioTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: StudioTheme.textPrimary),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: StudioTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SimilarTemplateCard extends StatelessWidget {
  const _SimilarTemplateCard({required this.template, required this.onTap});

  final CarouselTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final samples = template.layers
        .where((l) => l.isAssetImage)
        .map((l) => l.assetPath)
        .toList();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: StudioTheme.panelBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: StudioTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  width: double.infinity,
                  color: Color(template.backgroundColorValue),
                  child: samples.isNotEmpty
                      ? Row(
                          children: List.generate(2, (i) {
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Image.asset(
                                  samples[i % samples.length],
                                  fit: BoxFit.cover,
                                ),
                              ),
                            );
                          }),
                        )
                      : Center(
                          child: Container(
                            width: 36,
                            height: 5,
                            color: Color(template.accentColorValue),
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              template.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: StudioTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
