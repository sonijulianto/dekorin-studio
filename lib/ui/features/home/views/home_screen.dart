import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/project_repository.dart';
import '../../../../data/repositories/template_repository.dart';
import '../../../../domain/models/canvas_aspect_ratio.dart';
import '../../../../domain/models/carousel_project.dart';
import '../../../../domain/models/carousel_template.dart';
import '../../../../domain/models/community_template.dart';
import '../../../core/studio_theme.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../../auth/views/auth_sheet.dart';
import '../../auth/views/profile_sheet.dart';
import '../../editor/view_models/editor_view_model.dart';
import '../../editor/views/editor_screen.dart';
import '../../editor/widgets/background_pattern_painter.dart';
import 'community_template_preview_screen.dart';
import 'template_preview_screen.dart';

/// SCRL-style Home & Explore Templates gallery hosting templates and saved drafts.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.projectRepository,
    this.authViewModel,
    this.templateRepository,
  });

  final ProjectRepository projectRepository;
  final AuthViewModel? authViewModel;
  final TemplateRepository? templateRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _categories = [
    'Semua',
    'Recap',
    'Scrapbook',
    'Travel',
    'Editorial',
    'Bisnis',
    'Wedding',
    'Story',
    'Dark',
  ];

  int _selectedTab = 0; // 0 = Explore, 1 = Komunitas, 2 = Drafts
  String _selectedCategory = 'Semua';
  String _communityPriceFilter = ''; // '' | 'free' | 'paid'
  List<CarouselProject> _drafts = const [];
  List<CommunityTemplate> _communityTemplates = const [];
  bool _isLoadingDrafts = true;
  bool _isLoadingCommunity = false;
  String? _communityError;

  @override
  void initState() {
    super.initState();
    _loadDrafts();
  }

  Future<void> _loadDrafts() async {
    final loaded = await widget.projectRepository.loadDrafts();
    if (!mounted) return;
    setState(() {
      _drafts = loaded;
      _isLoadingDrafts = false;
    });
  }

  Future<void> _loadCommunityTemplates() async {
    final repo = widget.templateRepository;
    if (repo == null) return;

    setState(() {
      _isLoadingCommunity = true;
      _communityError = null;
    });
    try {
      final list = await repo.listTemplates(
        price: _communityPriceFilter.isEmpty ? null : _communityPriceFilter,
      );
      if (!mounted) return;
      setState(() {
        _communityTemplates = list;
        _isLoadingCommunity = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _communityError =
            'Belum terhubung ke server API. Jalankan dekorin_studio_api untuk melihat template komunitas.';
        _isLoadingCommunity = false;
      });
    }
  }

  Future<void> _openCommunityTemplate(CommunityTemplate tpl) async {
    final tplRepo = widget.templateRepository;
    final authVm = widget.authViewModel;
    if (tplRepo == null || authVm == null) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CommunityTemplatePreviewScreen(
          template: tpl,
          templateRepository: tplRepo,
          authViewModel: authVm,
          onAcquired: (acquiredProject, photoCount) {
            final newDraft = acquiredProject.copyWith(
              id: 'draft-${DateTime.now().millisecondsSinceEpoch}',
            );
            _openEditorWithProject(
              newDraft,
              promptPhotoCount: photoCount > 0 ? photoCount : null,
            );
          },
        ),
      ),
    );
  }

  Future<void> _openEditorWithProject(
    CarouselProject project, {
    CarouselTemplate? templateToApply,
    int? promptPhotoCount,
  }) async {
    final viewModel = EditorViewModel(
      initialProject: project,
      projectRepository: widget.projectRepository,
    );
    if (templateToApply != null) {
      viewModel.applyTemplate(templateToApply, emptyPhotoSlots: true);
      viewModel.renameProject(templateToApply.name);
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditorScreen(
          viewModel: viewModel,
          promptMultiPhotoLimit: promptPhotoCount ?? templateToApply?.photoCount,
          authViewModel: widget.authViewModel,
          templateRepository: widget.templateRepository,
        ),
      ),
    );
    await viewModel.saveCurrentDraft();
    viewModel.dispose();
    await _loadDrafts();
  }

  Future<void> _openTemplate(CarouselTemplate template) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TemplatePreviewScreen(
          template: template,
          onUseTemplate: (chosen) {
            final project = CarouselProject(
              id: 'draft-${DateTime.now().millisecondsSinceEpoch}',
              title: chosen.name,
              aspectRatio: chosen.aspectRatio,
              slideCount: chosen.slideCount,
              backgroundColorValue: chosen.backgroundColorValue,
              backgroundGradientKey: chosen.backgroundGradientKey,
              backgroundPatternKey: chosen.backgroundPatternKey,
            );
            _openEditorWithProject(project, templateToApply: chosen);
          },
        ),
      ),
    );
  }

  Future<void> _createBlankProject() async {
    final project = CarouselProject(
      id: 'draft-${DateTime.now().millisecondsSinceEpoch}',
      title: 'Carousel ${_drafts.length + 1}',
      aspectRatio: CanvasAspectRatio.portrait4x5,
      slideCount: 4,
      backgroundColorValue: 0xFFF7F4EF,
    );
    await _openEditorWithProject(project);
  }

  void _openAuthOrProfile() {
    final authVm = widget.authViewModel;
    if (authVm == null) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => authVm.isLoggedIn
          ? ProfileSheet(authViewModel: authVm)
          : AuthSheet(authViewModel: authVm),
    );
  }

  Future<void> _deleteDraft(String id) async {
    final updated = await widget.projectRepository.deleteDraft(id);
    if (!mounted) return;
    setState(() => _drafts = updated);
  }

  @override
  Widget build(BuildContext context) {
    final filteredTemplates = _selectedCategory == 'Semua'
        ? CarouselTemplate.presets
        : CarouselTemplate.presets
              .where((t) => t.category == _selectedCategory)
              .toList();

    return Scaffold(
      backgroundColor: StudioTheme.workspaceBg,
      body: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: StudioTheme.pillBorder,
                              width: 0.8,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              'assets/branding/dekorin_logo.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 11),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dekorin Studio',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                  color: StudioTheme.textPrimary,
                                ),
                              ),
                              Text(
                                'Seamless Carousel & Collage',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: StudioTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (widget.authViewModel != null)
                          ListenableBuilder(
                            listenable: widget.authViewModel!,
                            builder: (context, _) {
                              final user = widget.authViewModel!.user;
                              return InkWell(
                                onTap: _openAuthOrProfile,
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: user != null
                                        ? StudioTheme.accentSoft
                                        : StudioTheme.panelBg,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: user != null
                                          ? StudioTheme.accent.withValues(
                                              alpha: 0.5,
                                            )
                                          : StudioTheme.border,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        user != null
                                            ? Icons.toll_rounded
                                            : Icons.person_outline_rounded,
                                        size: 16,
                                        color: user != null
                                            ? StudioTheme.accent
                                            : StudioTheme.textPrimary,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        user != null
                                            ? '${user.creditBalance}'
                                            : 'Masuk',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: user != null
                                              ? StudioTheme.accent
                                              : StudioTheme.textPrimary,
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
                ),
                // Segmented Tabs: Explore | Draft Saya
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: StudioTheme.panelBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: StudioTheme.border),
                      ),
                      child: Row(
                        children: [
                          _TabPill(
                            label: 'Explore',
                            isActive: _selectedTab == 0,
                            onTap: () => setState(() => _selectedTab = 0),
                          ),
                          _TabPill(
                            label: 'Komunitas',
                            isActive: _selectedTab == 1,
                            onTap: () {
                              setState(() => _selectedTab = 1);
                              if (_communityTemplates.isEmpty &&
                                  !_isLoadingCommunity) {
                                _loadCommunityTemplates();
                              }
                            },
                          ),
                          _TabPill(
                            label: 'Draft (${_drafts.length})',
                            isActive: _selectedTab == 2,
                            onTap: () => setState(() => _selectedTab = 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),
                if (_selectedTab == 0) ...[
                  // Category filter chips
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 34,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final cat = _categories[index];
                          final isSelected = cat == _selectedCategory;
                          return InkWell(
                            onTap: () =>
                                setState(() => _selectedCategory = cat),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? StudioTheme.textPrimary
                                    : StudioTheme.panelBg,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: isSelected
                                      ? StudioTheme.textPrimary
                                      : StudioTheme.border,
                                ),
                              ),
                              child: Text(
                                cat,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? const Color(0xFF121214)
                                      : StudioTheme.textSecondary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  // Featured Spotlight card (when viewing Semua)
                  if (_selectedCategory == 'Semua' &&
                      filteredTemplates.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                        child: _FeaturedTemplateCard(
                          template: filteredTemplates.first,
                          onTap: () => _openTemplate(filteredTemplates.first),
                        ),
                      ),
                    ),
                  // Template Grid
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final list = _selectedCategory == 'Semua'
                            ? filteredTemplates.skip(1).toList()
                            : filteredTemplates;
                        final template = list[index];
                        return _HomeTemplateCard(
                          template: template,
                          onTap: () => _openTemplate(template),
                        );
                      },
                      childCount: _selectedCategory == 'Semua'
                          ? (filteredTemplates.length - 1).clamp(0, 999)
                          : filteredTemplates.length),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.90,
                          ),
                    ),
                  ),
                ] else if (_selectedTab == 1) ...[
                  // Community Marketplace filter row
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          for (final item in const [
                            ('', 'Semua'),
                            ('free', 'Gratis'),
                            ('paid', 'Berbayar'),
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: InkWell(
                                onTap: () {
                                  setState(
                                    () => _communityPriceFilter = item.$1,
                                  );
                                  _loadCommunityTemplates();
                                },
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _communityPriceFilter == item.$1
                                        ? StudioTheme.textPrimary
                                        : StudioTheme.panelBg,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: _communityPriceFilter == item.$1
                                          ? StudioTheme.textPrimary
                                          : StudioTheme.border,
                                    ),
                                  ),
                                  child: Text(
                                    item.$2,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _communityPriceFilter == item.$1
                                          ? const Color(0xFF121214)
                                          : StudioTheme.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          const Spacer(),
                          IconButton(
                            onPressed: _loadCommunityTemplates,
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(
                              Icons.refresh_rounded,
                              size: 20,
                              color: StudioTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  if (_isLoadingCommunity)
                    const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: StudioTheme.accent,
                        ),
                      ),
                    )
                  else if (_communityError != null)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(32, 0, 32, 80),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.cloud_off_rounded,
                                size: 42,
                                color: StudioTheme.textSecondary,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _communityError!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: StudioTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              OutlinedButton.icon(
                                onPressed: _loadCommunityTemplates,
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  size: 16,
                                ),
                                label: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (_communityTemplates.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 80),
                          child: Text(
                            'Belum ada template komunitas.\nJadilah kreator pertama!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: StudioTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final tpl = _communityTemplates[index];
                            return _CommunityTemplateCard(
                              template: tpl,
                              onTap: () => _openCommunityTemplate(tpl),
                            );
                          },
                          childCount: _communityTemplates.length,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.78,
                            ),
                      ),
                    ),
                ] else ...[
                  // Drafts Tab
                  if (_isLoadingDrafts)
                    const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: StudioTheme.accent,
                        ),
                      ),
                    )
                  else if (_drafts.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 80),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.layers_outlined,
                                size: 44,
                                color: StudioTheme.textSecondary,
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Belum ada draft tersimpan',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: StudioTheme.textPrimary,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Pilih template di Explore atau buat canvas baru.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: StudioTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
                      sliver: SliverList.separated(
                        itemCount: _drafts.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final draft = _drafts[index];
                          return _HomeDraftCard(
                            draft: draft,
                            onTap: () => _openEditorWithProject(draft),
                            onDelete: () => _deleteDraft(draft.id),
                          );
                        },
                      ),
                    ),
                ],
              ],
            ),
            // Floating bottom CTA pill
            Positioned(
              left: 0,
              right: 0,
              bottom: 18,
              child: Center(
                child: FilledButton.icon(
                  onPressed: _createBlankProject,
                  style: FilledButton.styleFrom(
                    backgroundColor: StudioTheme.textPrimary,
                    foregroundColor: const Color(0xFF121214),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 13,
                    ),
                    elevation: 10,
                    shadowColor: Colors.black87,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: const Text(
                    'Buat Baru',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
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

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? StudioTheme.surfaceBg : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: isActive
                  ? StudioTheme.textPrimary
                  : StudioTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedTemplateCard extends StatelessWidget {
  const _FeaturedTemplateCard({required this.template, required this.onTap});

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
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: StudioTheme.panelBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: StudioTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 150,
                width: double.infinity,
                color: Color(template.backgroundColorValue),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (template.backgroundPatternKey != 'none')
                      CustomPaint(
                        painter: BackgroundPatternPainter(
                          pattern: StudioBackgroundPattern.fromKey(
                            template.backgroundPatternKey,
                          ),
                          scale: 0.55,
                        ),
                      ),
                    Row(
                      children: List.generate(3, (i) {
                        final asset = samples.isNotEmpty
                            ? samples[i % samples.length]
                            : null;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Transform.rotate(
                              angle: i == 0 ? -0.05 : (i == 1 ? 0.04 : -0.03),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFCFBF7),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0x33000000),
                                      blurRadius: 8,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: asset != null
                                    ? Image.asset(asset, fit: BoxFit.cover)
                                    : const ColoredBox(
                                        color: Color(0xFFD5D4D8),
                                      ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'UNGGULAN',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: StudioTheme.accent,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        template.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: StudioTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${template.aspectRatio.label} · ${template.slideCount} slide · ${template.photoCount} foto',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: StudioTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: StudioTheme.accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Gunakan',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF181410),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTemplateCard extends StatelessWidget {
  const _HomeTemplateCard({required this.template, required this.onTap});

  final CarouselTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final samples = template.layers
        .where((l) => l.isAssetImage)
        .map((l) => l.assetPath)
        .toList();
    final bgColor = Color(template.backgroundColorValue);
    final accentColor = Color(template.accentColorValue);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: StudioTheme.panelBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: StudioTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: double.infinity,
                  color: bgColor,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (template.backgroundPatternKey != 'none')
                        CustomPaint(
                          painter: BackgroundPatternPainter(
                            pattern: StudioBackgroundPattern.fromKey(
                              template.backgroundPatternKey,
                            ),
                            scale: 0.45,
                          ),
                        ),
                      if (samples.isNotEmpty)
                        Row(
                          children: List.generate(2, (i) {
                            final asset = samples[i % samples.length];
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(5),
                                child: Transform.rotate(
                                  angle: i.isEven ? -0.04 : 0.04,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    color: const Color(0xFFFCFBF7),
                                    child: Image.asset(
                                      asset,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        )
                      else
                        Center(
                          child: Container(
                            width: 44,
                            height: 6,
                            decoration: BoxDecoration(
                              color: accentColor,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 9),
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
            const SizedBox(height: 2),
            Text(
              '${template.aspectRatio.label} · ${template.slideCount} slide'
              '${template.photoCount > 0 ? ' · ${template.photoCount} foto' : ''}',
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

class _CommunityTemplateCard extends StatelessWidget {
  const _CommunityTemplateCard({required this.template, required this.onTap});

  final CommunityTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final coverUrl = template.previewUrls.isNotEmpty
        ? template.previewUrls.first
        : null;

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          color: StudioTheme.panelBg,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (coverUrl != null)
                Image.network(
                  coverUrl,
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
                )
              else
                const ColoredBox(
                  color: StudioTheme.surfaceBg,
                  child: Center(
                    child: Icon(
                      Icons.view_carousel_rounded,
                      color: StudioTheme.textSecondary,
                    ),
                  ),
                ),
              // Subtle bottom gradient
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 70,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xBB000000)],
                    ),
                  ),
                ),
              ),
              // Price pill top-left
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: template.isFree
                        ? const Color(0xCC1E1F24)
                        : StudioTheme.accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!template.isFree) ...[
                        const Icon(
                          Icons.toll_rounded,
                          size: 11,
                          color: Color(0xFF181410),
                        ),
                        const SizedBox(width: 3),
                      ],
                      Text(
                        template.isFree
                            ? 'GRATIS'
                            : '${template.priceCredits} Credit',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: template.isFree
                              ? Colors.white
                              : const Color(0xFF181410),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Title & stats bottom
              Positioned(
                left: 10,
                right: 10,
                bottom: 9,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      template.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${template.photoCount} foto · ${template.slideCount} slide',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFFD5D6DC),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeDraftCard extends StatelessWidget {
  const _HomeDraftCard({
    required this.draft,
    required this.onTap,
    required this.onDelete,
  });

  final CarouselProject draft;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: StudioTheme.panelBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: StudioTheme.border),
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 44,
              decoration: BoxDecoration(
                color: Color(draft.backgroundColorValue),
                borderRadius: BorderRadius.circular(8),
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
                children: [
                  Text(
                    draft.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: StudioTheme.textPrimary,
                    ),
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
              color: const Color(0xFFE57373),
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded, size: 19),
            ),
          ],
        ),
      ),
    );
  }
}
