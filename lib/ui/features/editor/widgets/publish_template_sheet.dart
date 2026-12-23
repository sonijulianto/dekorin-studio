import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/template_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../data/services/carousel_export_service.dart';
import '../../../../domain/models/carousel_project.dart';
import '../../../core/studio_theme.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../../auth/views/auth_sheet.dart';

/// Bottom sheet allowing authenticated creators to publish the current carousel as a free or paid template.
class PublishTemplateSheet extends StatefulWidget {
  const PublishTemplateSheet({
    super.key,
    required this.project,
    required this.exportService,
    required this.authViewModel,
    required this.templateRepository,
  });

  final CarouselProject project;
  final CarouselExportService exportService;
  final AuthViewModel authViewModel;
  final TemplateRepository templateRepository;

  @override
  State<PublishTemplateSheet> createState() => _PublishTemplateSheetState();
}

class _PublishTemplateSheetState extends State<PublishTemplateSheet> {
  static const List<String> _categories = [
    'Recap',
    'Scrapbook',
    'Travel',
    'Editorial',
    'Bisnis',
    'Wedding',
    'Story',
    'Dark',
  ];

  static const List<int> _pricePresets = [10, 25, 50, 100];

  late final TextEditingController _titleController;
  final TextEditingController _descController = TextEditingController();
  String _selectedCategory = 'Scrapbook';
  bool _isPaid = false;
  int _priceCredits = 25;

  List<Uint8List>? _previewSlides;
  bool _isRendering = true;
  bool _isPublishing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.project.title);
    _renderPreviews();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _renderPreviews() async {
    setState(() {
      _isRendering = true;
      _errorMessage = null;
    });
    try {
      final slides = await widget.exportService.renderSlides(widget.project);
      if (!mounted) return;
      setState(() {
        _previewSlides = slides;
        _isRendering = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal membuat preview slide: $e';
        _isRendering = false;
      });
    }
  }

  Future<void> _publish() async {
    final title = _titleController.text.trim();
    final previews = _previewSlides;
    if (title.isEmpty) {
      setState(() => _errorMessage = 'Judul template wajib diisi.');
      return;
    }
    if (previews == null || previews.isEmpty) {
      setState(() => _errorMessage = 'Preview slide wajib tersedia.');
      return;
    }

    setState(() {
      _isPublishing = true;
      _errorMessage = null;
    });

    try {
      await widget.templateRepository.publishTemplate(
        project: widget.project,
        title: title,
        description: _descController.text.trim(),
        category: _selectedCategory,
        priceCredits: _isPaid ? _priceCredits : 0,
        previewSlides: previews,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Template "$title" berhasil dipublish ke Explore Dekorin Studio!',
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isPublishing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Gagal terhubung ke server. Pastikan API Golang sedang berjalan.';
        _isPublishing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListenableBuilder(
      listenable: widget.authViewModel,
      builder: (context, _) {
        final isLoggedIn = widget.authViewModel.isLoggedIn;

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
              decoration: const BoxDecoration(
                color: StudioTheme.panelBg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                border: Border(top: BorderSide(color: StudioTheme.border)),
              ),
              child: !isLoggedIn
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _handle(),
                        const Icon(
                          Icons.cloud_upload_outlined,
                          size: 42,
                          color: StudioTheme.accent,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Masuk untuk Publish Template',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: StudioTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Bagikan template secara gratis atau dapatkan 80% Dekorin Credit setiap kali dipakai orang lain.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: StudioTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: () {
                            showModalBottomSheet<bool>(
                              context: context,
                              backgroundColor: Colors.transparent,
                              isScrollControlled: true,
                              builder: (_) => AuthSheet(
                                authViewModel: widget.authViewModel,
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: StudioTheme.accent,
                            foregroundColor: const Color(0xFF181410),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          child: const Text(
                            'Masuk / Daftar (+100 Credit)',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    )
                  : SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _handle(),
                          const Row(
                            children: [
                              Icon(
                                Icons.cloud_upload_rounded,
                                size: 20,
                                color: StudioTheme.accent,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Publish ke Komunitas',
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                  color: StudioTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Preview slide wajib disertakan agar user lain melihat hasilnya. Foto pribadimu otomatis diubah jadi slot kosong (+) saat dipakai.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: StudioTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Mandatory preview strip
                          SizedBox(
                            height: 108,
                            child: _isRendering
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      color: StudioTheme.accent,
                                    ),
                                  )
                                : (_previewSlides == null ||
                                      _previewSlides!.isEmpty)
                                ? const Center(
                                    child: Text(
                                      'Preview tidak tersedia',
                                      style: TextStyle(
                                        color: StudioTheme.textSecondary,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: _previewSlides!.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: 8),
                                    itemBuilder: (context, index) => ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: AspectRatio(
                                        aspectRatio:
                                            widget.project.aspectRatio.ratio,
                                        child: Image.memory(
                                          _previewSlides![index],
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _titleController,
                            decoration: _inputDecoration('Judul Template'),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _descController,
                            maxLines: 2,
                            decoration: _inputDecoration(
                              'Deskripsi singkat (opsional)',
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 30,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _categories.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 6),
                              itemBuilder: (context, index) {
                                final cat = _categories[index];
                                final isSelected = cat == _selectedCategory;
                                return InkWell(
                                  onTap: () =>
                                      setState(() => _selectedCategory = cat),
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? StudioTheme.accent
                                          : StudioTheme.surfaceBg,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: isSelected
                                            ? StudioTheme.accent
                                            : StudioTheme.border,
                                      ),
                                    ),
                                    child: Text(
                                      cat,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? const Color(0xFF181410)
                                            : StudioTheme.textPrimary,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                          // Free vs Paid switch
                          Row(
                            children: [
                              Expanded(
                                child: _PriceModeChip(
                                  label: 'Gratis',
                                  isActive: !_isPaid,
                                  onTap: () => setState(() => _isPaid = false),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _PriceModeChip(
                                  label: 'Berbayar (Credit)',
                                  isActive: _isPaid,
                                  onTap: () => setState(() => _isPaid = true),
                                ),
                              ),
                            ],
                          ),
                          if (_isPaid) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: _pricePresets.map((amount) {
                                final selected = _priceCredits == amount;
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    child: InkWell(
                                      onTap: () => setState(
                                        () => _priceCredits = amount,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? StudioTheme.accentSoft
                                              : StudioTheme.surfaceBg,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: selected
                                                ? StudioTheme.accent
                                                : StudioTheme.border,
                                          ),
                                        ),
                                        child: Text(
                                          '$amount',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? StudioTheme.accent
                                                : StudioTheme.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Bagi hasil 80/20: Kamu dapat ${(_priceCredits * 0.8).floor()} Credit per pembelian.',
                              style: const TextStyle(
                                fontSize: 11,
                                color: StudioTheme.accent,
                              ),
                            ),
                          ],
                          if (_errorMessage != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _errorMessage!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFFFB4B4),
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: (_isRendering || _isPublishing)
                                ? null
                                : _publish,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF121214),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            icon: _isPublishing
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF121214),
                                    ),
                                  )
                                : const Icon(
                                    Icons.cloud_upload_rounded,
                                    size: 18,
                                  ),
                            label: Text(
                              _isPublishing
                                  ? 'Mengunggah...'
                                  : 'Publish Template',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _handle() {
    return Center(
      child: Container(
        width: 38,
        height: 4,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: StudioTheme.border,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: StudioTheme.surfaceBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: StudioTheme.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: StudioTheme.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: StudioTheme.accent),
      ),
    );
  }
}

class _PriceModeChip extends StatelessWidget {
  const _PriceModeChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? StudioTheme.accent : StudioTheme.surfaceBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? StudioTheme.accent : StudioTheme.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isActive ? const Color(0xFF181410) : StudioTheme.textPrimary,
          ),
        ),
      ),
    );
  }
}
