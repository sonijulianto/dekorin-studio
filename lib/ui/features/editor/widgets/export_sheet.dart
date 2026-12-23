import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../data/services/carousel_export_service.dart';
import '../../../../domain/models/carousel_project.dart';
import '../../../core/studio_theme.dart';

/// Bottom sheet that auto-slices the project, previews each HD slide, and saves them to gallery.
class ExportSheet extends StatefulWidget {
  const ExportSheet({
    super.key,
    required this.project,
    required this.exportService,
  });

  final CarouselProject project;
  final CarouselExportService exportService;

  @override
  State<ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends State<ExportSheet> {
  List<Uint8List>? _slides;
  bool _isRendering = true;
  bool _isSaving = false;
  bool _savedSuccessfully = false;
  String? _errorMessage;
  int _progressCurrent = 0;
  int _progressTotal = 0;

  @override
  void initState() {
    super.initState();
    _progressTotal = widget.project.slideCount;
    _renderPreview();
  }

  Future<void> _renderPreview() async {
    setState(() {
      _isRendering = true;
      _errorMessage = null;
      _progressCurrent = 0;
      _progressTotal = widget.project.slideCount;
    });

    try {
      final rendered = await widget.exportService.renderSlides(
        widget.project,
        onProgress: (done, total) {
          if (!mounted) return;
          setState(() {
            _progressCurrent = done;
            _progressTotal = total;
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _slides = rendered;
        _isRendering = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isRendering = false;
        _errorMessage = 'Gagal merender slide: $e';
      });
    }
  }

  Future<void> _saveAllToGallery() async {
    final slides = _slides;
    if (slides == null || slides.isEmpty || _isSaving) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _savedSuccessfully = false;
      _progressCurrent = 0;
      _progressTotal = slides.length;
    });

    try {
      await widget.exportService.saveSlidesToGallery(
        widget.project,
        slides,
        onProgress: (done, total) {
          if (!mounted) return;
          setState(() {
            _progressCurrent = done;
            _progressTotal = total;
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _savedSuccessfully = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = e is StateError
            ? e.message
            : 'Gagal menyimpan ke galeri. Coba periksa izin penyimpanan.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ratio = widget.project.aspectRatio;
    final progressValue = _progressTotal > 0
        ? _progressCurrent / _progressTotal
        : 0.0;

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
                  Icons.ios_share_rounded,
                  size: 19,
                  color: StudioTheme.accent,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Export & Auto-Slice HD',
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
            const SizedBox(height: 2),
            Text(
              '${widget.project.slideCount} slide · ${ratio.exportWidth} × ${ratio.exportHeight} px · PNG',
              style: const TextStyle(
                fontSize: 12.5,
                color: StudioTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            if (_isRendering) ...[
              LinearProgressIndicator(
                value: progressValue,
                backgroundColor: StudioTheme.surfaceBg,
                color: StudioTheme.accent,
                borderRadius: BorderRadius.circular(999),
              ),
              const SizedBox(height: 10),
              Text(
                'Memotong slide $_progressCurrent dari $_progressTotal...',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: StudioTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
            ] else if (_slides != null) ...[
              SizedBox(
                height: 170,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _slides!.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: AspectRatio(
                              aspectRatio: ratio.ratio,
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(color: StudioTheme.border),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Image.memory(
                                  _slides![index],
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Slide ${index + 1}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: StudioTheme.textSecondary,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0x33E57373),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0x88E57373)),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFFFFB4B4),
                  ),
                ),
              ),
            ],
            if (_savedSuccessfully) ...[
              Container(
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0x2866BB6A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0x8066BB6A)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 17,
                      color: Color(0xFF81C784),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Tersimpan di album "Dekorin Studio"',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFA5D6A7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (_isSaving) ...[
              LinearProgressIndicator(
                value: progressValue,
                backgroundColor: StudioTheme.surfaceBg,
                color: StudioTheme.accent,
                borderRadius: BorderRadius.circular(999),
              ),
              const SizedBox(height: 8),
              Text(
                'Menyimpan slide $_progressCurrent dari $_progressTotal ke galeri...',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: StudioTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
            ],
            FilledButton.icon(
              onPressed: (_isRendering || _isSaving || _slides == null)
                  ? null
                  : _saveAllToGallery,
              style: FilledButton.styleFrom(
                backgroundColor: StudioTheme.accent,
                foregroundColor: const Color(0xFF181410),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(
                _savedSuccessfully
                    ? Icons.check_rounded
                    : Icons.download_rounded,
                size: 19,
              ),
              label: Text(
                _savedSuccessfully
                    ? 'Simpan Ulang ke Galeri'
                    : 'Simpan Semua ke Galeri',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
