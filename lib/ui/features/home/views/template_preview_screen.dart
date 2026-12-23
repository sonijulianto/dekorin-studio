import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../data/services/carousel_export_service.dart';
import '../../../../domain/models/canvas_aspect_ratio.dart';
import '../../../../domain/models/carousel_project.dart';
import '../../../../domain/models/carousel_template.dart';
import '../../../core/studio_theme.dart';
import '../../editor/widgets/background_pattern_painter.dart';

/// SCRL-style template preview screen with swipeable sample slides, overlay similar cards,
/// and a bottom CTA that morphs into a scroll-to-top button while scrolling down.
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
  final ScrollController _scrollController = ScrollController();
  late final CarouselExportService _exportService;
  late CarouselTemplate _activeTemplate;

  final Set<String> _favoriteIds = {};
  List<Uint8List>? _slides;
  bool _isRendering = true;
  int _currentPage = 0;
  bool _showScrollToTop = false;

  @override
  void initState() {
    super.initState();
    _exportService = widget.exportService ?? CarouselExportService();
    _activeTemplate = widget.template;
    _scrollController.addListener(_handleScroll);
    _renderSampleSlides();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    final shouldShow = _scrollController.hasClients &&
        _scrollController.offset > 200;
    if (shouldShow != _showScrollToTop) {
      setState(() => _showScrollToTop = shouldShow);
    }
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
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
    _scrollToTop();
    _renderSampleSlides();
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (!_favoriteIds.add(id)) {
        _favoriteIds.remove(id);
      }
    });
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
              controller: _scrollController,
              slivers: [
                // Top spacer so floating header never covers the preview card
                const SliverToBoxAdapter(child: SizedBox(height: 62)),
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
                // Section: Template Serupa (full-bleed SCRL-style cards)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Text(
                      'Template Serupa',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: StudioTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 110),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = similarTemplates[index];
                        return _SimilarTemplateCard(
                          template: item,
                          isFavorite: _favoriteIds.contains(item.id),
                          onFavoriteTap: () => _toggleFavorite(item.id),
                          onTap: () => _switchTemplate(item),
                        );
                      },
                      childCount: similarTemplates.length,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.78,
                        ),
                  ),
                ),
              ],
            ),
            // Floating header: circular back button + centered "Template" title
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      StudioTheme.workspaceBg,
                      StudioTheme.workspaceBg.withValues(alpha: 0.85),
                      StudioTheme.workspaceBg.withValues(alpha: 0.0),
                    ],
                  ),
                ),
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
            // Morphing bottom action: "Gunakan Template" <-> circular scroll-to-top button
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.85, end: 1.0).animate(anim),
                      child: child,
                    ),
                  ),
                  child: _showScrollToTop
                      ? Material(
                          key: const ValueKey('scroll-top'),
                          color: const Color(0xEE101114),
                          shape: const CircleBorder(
                            side: BorderSide(
                              color: StudioTheme.pillBorder,
                              width: 0.9,
                            ),
                          ),
                          elevation: 12,
                          shadowColor: Colors.black87,
                          child: InkWell(
                            onTap: _scrollToTop,
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 52,
                              height: 52,
                              child: Icon(
                                Icons.keyboard_arrow_up_rounded,
                                size: 28,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        )
                      : SizedBox(
                          key: const ValueKey('use-template'),
                          width: double.infinity,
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

/// Full-bleed SCRL-style "Template Serupa" card with heart toggle and overlaid stat pills.
class _SimilarTemplateCard extends StatelessWidget {
  const _SimilarTemplateCard({
    required this.template,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onTap,
  });

  final CarouselTemplate template;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final samples = template.layers
        .where((l) => l.isAssetImage)
        .map((l) => l.assetPath)
        .toList();
    final pattern = StudioBackgroundPattern.fromKey(
      template.backgroundPatternKey,
    );
    final grad = StudioBackgroundGradient.fromKey(
      template.backgroundGradientKey,
    );

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: Color(template.backgroundColorValue),
            gradient: grad != StudioBackgroundGradient.none
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(grad.startColor), Color(grad.endColor)],
                  )
                : null,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Patterned background if template uses one
              if (pattern != StudioBackgroundPattern.none)
                CustomPaint(
                  painter: BackgroundPatternPainter(
                    pattern: pattern,
                    scale: 0.65,
                  ),
                ),
              // Full-bleed sample photo collage preview
              if (samples.length >= 2)
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Transform.rotate(
                          angle: -0.025,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x33000000),
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              samples[0],
                              fit: BoxFit.cover,
                              height: 150,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Transform.rotate(
                          angle: 0.025,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x33000000),
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              samples[1],
                              fit: BoxFit.cover,
                              height: 150,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else if (samples.length == 1)
                Image.asset(samples.first, fit: BoxFit.cover)
              else
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      template.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(template.accentColorValue),
                      ),
                    ),
                  ),
                ),
              // Subtle bottom vignette so overlaid pills stay crisp
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0x66000000)],
                    ),
                  ),
                ),
              ),
              // Top-right circular favorite heart button
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: onFavoriteTap,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: Color(0x8832343A),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 16,
                      color: isFavorite
                          ? const Color(0xFFFF6B81)
                          : Colors.white,
                    ),
                  ),
                ),
              ),
              // Bottom-left overlaid pills: photo count + slide count
              Positioned(
                left: 8,
                bottom: 8,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _OverlayPill(
                      icon: Icons.photo_outlined,
                      label: '${template.photoCount}',
                    ),
                    const SizedBox(width: 5),
                    _OverlayPill(
                      icon: Icons.view_carousel_outlined,
                      label: '${template.slideCount}',
                    ),
                  ],
                ),
              ),
              // Bottom-right compact dots pill
              Positioned(
                right: 8,
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x9932343A),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MiniDot(active: true),
                      const SizedBox(width: 3),
                      _MiniDot(active: false),
                      const SizedBox(width: 3),
                      _MiniDot(active: false),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverlayPill extends StatelessWidget {
  const _OverlayPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: const Color(0x9932343A),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.5, color: Colors.white),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniDot extends StatelessWidget {
  const _MiniDot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4.5,
      height: 4.5,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? Colors.white : Colors.white.withValues(alpha: 0.45),
      ),
    );
  }
}
