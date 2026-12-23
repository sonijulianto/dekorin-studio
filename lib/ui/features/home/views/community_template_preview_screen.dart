import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/template_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../domain/models/carousel_project.dart';
import '../../../../domain/models/community_template.dart';
import '../../../core/studio_theme.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../../auth/views/auth_sheet.dart';

/// Preview screen for community-published templates with swipeable server previews,
/// report action, and free unlock / Dekorin Credit purchase (80/20 split).
class CommunityTemplatePreviewScreen extends StatefulWidget {
  const CommunityTemplatePreviewScreen({
    super.key,
    required this.template,
    required this.templateRepository,
    required this.authViewModel,
    required this.onAcquired,
  });

  final CommunityTemplate template;
  final TemplateRepository templateRepository;
  final AuthViewModel authViewModel;
  final void Function(CarouselProject project, int photoCount) onAcquired;

  @override
  State<CommunityTemplatePreviewScreen> createState() =>
      _CommunityTemplatePreviewScreenState();
}

class _CommunityTemplatePreviewScreenState
    extends State<CommunityTemplatePreviewScreen> {
  final PageController _pageController = PageController(viewportFraction: 0.90);
  int _currentPage = 0;
  bool _isAcquiring = false;
  String? _errorMessage;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _handleAcquire() async {
    if (!widget.authViewModel.isLoggedIn) {
      final loggedIn = await showModalBottomSheet<bool>(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => AuthSheet(authViewModel: widget.authViewModel),
      );
      if (loggedIn != true || !mounted) return;
    }

    setState(() {
      _isAcquiring = true;
      _errorMessage = null;
    });

    try {
      final result = await widget.templateRepository.acquireTemplate(
        widget.template.id,
      );
      widget.authViewModel.updateCreditBalance(result.newBalance);

      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onAcquired(result.project, widget.template.photoCount);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isAcquiring = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal terhubung ke server.';
        _isAcquiring = false;
      });
    }
  }

  Future<void> _showReportDialog() async {
    if (!widget.authViewModel.isLoggedIn) {
      await showModalBottomSheet<bool>(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => AuthSheet(authViewModel: widget.authViewModel),
      );
      return;
    }

    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Laporkan Template'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Jelaskan alasan laporan (mis. konten tidak pantas / hak cipta)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (reason == null || reason.isEmpty || !mounted) return;
    try {
      await widget.templateRepository.reportTemplate(widget.template.id, reason);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan dikirim. Terima kasih!')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengirim laporan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tpl = widget.template;
    final previews = tpl.previewUrls;

    return Scaffold(
      backgroundColor: StudioTheme.workspaceBg,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(0, 62, 0, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Swipeable uploaded preview slides
                  AspectRatio(
                    aspectRatio: tpl.aspectRatio == 'story9x16'
                        ? 0.72
                        : (tpl.aspectRatio == 'square1x1' ? 1.05 : 0.88),
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        if (previews.isEmpty)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 18),
                            decoration: BoxDecoration(
                              color: StudioTheme.panelBg,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                color: StudioTheme.textSecondary,
                                size: 36,
                              ),
                            ),
                          )
                        else
                          PageView.builder(
                            controller: _pageController,
                            itemCount: previews.length,
                            onPageChanged: (i) =>
                                setState(() => _currentPage = i),
                            itemBuilder: (context, index) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.network(
                                  previews[index],
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const ColoredBox(
                                    color: StudioTheme.surfaceBg,
                                    child: Center(
                                      child: Icon(
                                        Icons.broken_image_rounded,
                                        color: StudioTheme.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (previews.length > 1)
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
                                children: List.generate(previews.length, (i) {
                                  final active = i == _currentPage;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    width: active ? 7 : 5.5,
                                    height: active ? 7 : 5.5,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: active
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _Badge(label: tpl.category),
                        _Badge(
                          icon: Icons.photo_outlined,
                          label: '${tpl.photoCount}',
                        ),
                        _Badge(
                          icon: Icons.view_carousel_outlined,
                          label: '${tpl.slideCount}',
                        ),
                        _Badge(
                          icon: Icons.toll_rounded,
                          label: tpl.isFree
                              ? 'Gratis'
                              : '${tpl.priceCredits} Credit',
                          highlight: !tpl.isFree,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    child: Text(
                      tpl.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: StudioTheme.textPrimary,
                      ),
                    ),
                  ),
                  if (tpl.creator != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                      child: Text(
                        'oleh ${tpl.creator!.displayName} · ${tpl.usesCount}x dipakai',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: StudioTheme.textSecondary,
                        ),
                      ),
                    ),
                  if (tpl.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: Text(
                        tpl.description,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: StudioTheme.textSecondary,
                        ),
                      ),
                    ),
                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                      child: Container(
                        padding: const EdgeInsets.all(10),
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
                    ),
                ],
              ),
            ),
            // Floating header
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Material(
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
                    const Text(
                      'Komunitas',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: StudioTheme.textPrimary,
                      ),
                    ),
                    Material(
                      color: StudioTheme.pillBg,
                      shape: const CircleBorder(
                        side: BorderSide(
                          color: StudioTheme.pillBorder,
                          width: 0.7,
                        ),
                      ),
                      child: InkWell(
                        onTap: _showReportDialog,
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 42,
                          height: 42,
                          child: Icon(
                            Icons.flag_outlined,
                            size: 19,
                            color: StudioTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Floating CTA pill
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: FilledButton(
                onPressed: _isAcquiring ? null : _handleAcquire,
                style: FilledButton.styleFrom(
                  backgroundColor: tpl.isFree
                      ? Colors.white
                      : StudioTheme.accent,
                  foregroundColor: const Color(0xFF121214),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  elevation: 12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: _isAcquiring
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF121214),
                        ),
                      )
                    : Text(
                        tpl.isFree
                            ? 'Gunakan Template (Gratis)'
                            : 'Beli Template · ${tpl.priceCredits} Credit',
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

class _Badge extends StatelessWidget {
  const _Badge({required this.label, this.icon, this.highlight = false});

  final String label;
  final IconData? icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: highlight ? StudioTheme.accentSoft : StudioTheme.surfaceBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: highlight ? StudioTheme.accent : StudioTheme.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 13.5,
              color: highlight ? StudioTheme.accent : StudioTheme.textPrimary,
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: highlight ? StudioTheme.accent : StudioTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
