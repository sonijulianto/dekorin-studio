import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../data/services/carousel_export_service.dart';
import '../../../../domain/models/carousel_project.dart';
import '../../../core/studio_theme.dart';
import '../widgets/export_sheet.dart';

/// Full-screen swipeable Instagram-style carousel preview to check seamless slide edges.
class InstagramPreviewScreen extends StatefulWidget {
  const InstagramPreviewScreen({
    super.key,
    required this.project,
    required this.exportService,
  });

  final CarouselProject project;
  final CarouselExportService exportService;

  @override
  State<InstagramPreviewScreen> createState() => _InstagramPreviewScreenState();
}

class _InstagramPreviewScreenState extends State<InstagramPreviewScreen> {
  final PageController _pageController = PageController();
  List<Uint8List>? _slides;
  bool _isLoading = true;
  String? _error;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _renderPreviewSlides();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _renderPreviewSlides() async {
    try {
      final rendered = await widget.exportService.renderSlides(widget.project);
      if (!mounted) return;
      setState(() {
        _slides = rendered;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat preview: $e';
        _isLoading = false;
      });
    }
  }

  void _openExport() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ExportSheet(
        project: widget.project,
        exportService: widget.exportService,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ratio = widget.project.aspectRatio;
    final slides = _slides;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0C),
        title: const Text(
          'Preview Instagram',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _isLoading ? null : _openExport,
              style: FilledButton.styleFrom(
                backgroundColor: StudioTheme.accent,
                foregroundColor: const Color(0xFF181410),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                minimumSize: const Size(0, 32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: const Text(
                'Export',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: StudioTheme.accent),
                    SizedBox(height: 12),
                    Text(
                      'Menyiapkan preview slide...',
                      style: TextStyle(color: StudioTheme.textSecondary),
                    ),
                  ],
                ),
              )
            : _error != null
            ? Center(
                child: Text(
                  _error!,
                  style: const TextStyle(color: Color(0xFFFFB4B4)),
                ),
              )
            : Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF141518),
                        border: Border.symmetric(
                          horizontal: const BorderSide(
                            color: StudioTheme.border,
                          ),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Mock IG post header
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'dekorin.studio',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: StudioTheme.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        widget.project.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: StudioTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.more_horiz_rounded,
                                  color: StudioTheme.textPrimary,
                                ),
                              ],
                            ),
                          ),
                          // Swipeable seamless carousel viewport
                          AspectRatio(
                            aspectRatio: ratio.ratio,
                            child: Stack(
                              children: [
                                PageView.builder(
                                  controller: _pageController,
                                  itemCount: slides!.length,
                                  onPageChanged: (index) =>
                                      setState(() => _currentPage = index),
                                  itemBuilder: (context, index) => Image.memory(
                                    slides[index],
                                    fit: BoxFit.cover,
                                    gaplessPlayback: true,
                                  ),
                                ),
                                Positioned(
                                  top: 12,
                                  right: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xB8000000),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${_currentPage + 1}/${slides.length}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Mock IG action row + page indicator dots
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.favorite_border_rounded,
                                      size: 23,
                                      color: StudioTheme.textPrimary,
                                    ),
                                    SizedBox(width: 14),
                                    Icon(
                                      Icons.mode_comment_outlined,
                                      size: 21,
                                      color: StudioTheme.textPrimary,
                                    ),
                                    SizedBox(width: 14),
                                    Icon(
                                      Icons.send_outlined,
                                      size: 21,
                                      color: StudioTheme.textPrimary,
                                    ),
                                    Spacer(),
                                    Icon(
                                      Icons.bookmark_border_rounded,
                                      size: 23,
                                      color: StudioTheme.textPrimary,
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(slides.length, (i) {
                                    final isActive = i == _currentPage;
                                    return AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 3,
                                      ),
                                      width: isActive ? 7 : 5.5,
                                      height: isActive ? 7 : 5.5,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isActive
                                            ? StudioTheme.accent
                                            : StudioTheme.textSecondary
                                                  .withValues(alpha: 0.45),
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
