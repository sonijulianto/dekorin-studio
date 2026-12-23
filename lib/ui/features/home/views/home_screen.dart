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

/// SCRL-inspired main Home screen with editorial horizontal carousels, quick-action cards,
/// full-bleed template cards, and a floating glassmorphic bottom navigation dock + `+` FAB.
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
  static const List<String> _homeChips = [
    'Untukmu',
    'Semua',
    'Baru',
    'Recap',
    'Scrapbook',
    'Bisnis',
    'Wedding',
    'Story',
    'Dark',
  ];

  final Set<String> _favoriteIds = {};
  final TextEditingController _searchController = TextEditingController();

  int _navIndex = 0; // 0 = Beranda, 1 = Template, 2 = Proyek, 3 = Profil
  String _selectedChip = 'Untukmu';
  bool _showSearch = false;
  bool _onlyFavorites = false;
  String _searchQuery = '';
  int _templateSubTab = 0; // 0 = Bawaan, 1 = Komunitas
  String _communityPriceFilter = '';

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
            'Belum terhubung ke server API. Periksa koneksi lalu coba lagi.';
        _isLoadingCommunity = false;
      });
    }
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (!_favoriteIds.add(id)) {
        _favoriteIds.remove(id);
      }
    });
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

  Future<void> _deleteDraft(String id) async {
    final updated = await widget.projectRepository.deleteDraft(id);
    if (!mounted) return;
    setState(() => _drafts = updated);
  }

  List<CarouselTemplate> _filteredBuiltInTemplates() {
    Iterable<CarouselTemplate> list = CarouselTemplate.presets;
    if (_onlyFavorites) {
      list = list.where((t) => _favoriteIds.contains(t.id));
    }
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      list = list.where(
        (t) =>
            t.name.toLowerCase().contains(q) ||
            t.category.toLowerCase().contains(q) ||
            t.description.toLowerCase().contains(q),
      );
    }
    if (_selectedChip != 'Untukmu' &&
        _selectedChip != 'Semua' &&
        _selectedChip != 'Baru') {
      list = list.where((t) => t.category == _selectedChip);
    }
    return list.toList();
  }

  @override
  Widget build(BuildContext context) {
    final allFiltered = _filteredBuiltInTemplates();

    return Scaffold(
      backgroundColor: StudioTheme.workspaceBg,
      body: SafeArea(
        child: Stack(
          children: [
            if (_navIndex == 0)
              _buildBerandaFeed(allFiltered)
            else if (_navIndex == 1)
              _buildTemplatesDirectory(allFiltered)
            else
              _buildProjectsView(),
            // Top floating SCRL header overlay
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildFloatingHeader(),
            ),
            // Floating SCRL Bottom Navigation Capsule + Detached '+' Circle Button
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: _buildBottomDock(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            StudioTheme.workspaceBg,
            StudioTheme.workspaceBg.withValues(alpha: 0.90),
            StudioTheme.workspaceBg.withValues(alpha: 0.0),
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Left circular Favorites button
              _HeaderCircleButton(
                icon: _onlyFavorites
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                iconColor: _onlyFavorites
                    ? const Color(0xFFFF6B81)
                    : StudioTheme.textPrimary,
                tooltip: 'Favorit',
                onTap: () => setState(() => _onlyFavorites = !_onlyFavorites),
              ),
              // Center Dekorin Studio Logo + Wordmark
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        'assets/branding/dekorin_logo.png',
                        width: 24,
                        height: 24,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 7),
                    const Text(
                      'DEKORIN',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                        color: StudioTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              // Right circular Search button
              _HeaderCircleButton(
                icon: _showSearch ? Icons.close_rounded : Icons.search_rounded,
                tooltip: 'Cari template',
                onTap: () {
                  setState(() {
                    _showSearch = !_showSearch;
                    if (!_showSearch) {
                      _searchController.clear();
                      _searchQuery = '';
                    }
                  });
                },
              ),
            ],
          ),
          if (_showSearch) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Cari template (mis. Plaid, Wedding, Promo)...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 19,
                  color: StudioTheme.textSecondary,
                ),
                filled: true,
                fillColor: StudioTheme.panelBg,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: const BorderSide(color: StudioTheme.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: const BorderSide(color: StudioTheme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: const BorderSide(color: StudioTheme.accent),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBerandaFeed(List<CarouselTemplate> filtered) {
    final latestDraft = _drafts.isNotEmpty ? _drafts.first : null;
    final topPad = _showSearch ? 118.0 : 64.0;

    final festive = CarouselTemplate.presets
        .where(
          (t) =>
              t.id == 'cozy-plaid-holidays' ||
              t.id == 'wedding-editorial' ||
              t.id == 'birthday-scrapbook' ||
              t.id == 'save-the-date',
        )
        .toList();
    final analog = CarouselTemplate.presets
        .where(
          (t) =>
              t.id == 'recap-2026' ||
              t.id == 'photo-dump-aesthetic' ||
              t.id == 'picnic-gingham' ||
              t.id == 'graph-journal-notes',
        )
        .toList();
    final business = CarouselTemplate.presets
        .where(
          (t) =>
              t.category == 'Bisnis' ||
              t.category == 'Editorial',
        )
        .toList();
    final travelStory = CarouselTemplate.presets
        .where(
          (t) =>
              t.category == 'Travel' ||
              t.category == 'Story' ||
              t.category == 'Dark',
        )
        .toList();

    final isFiltering =
        _selectedChip != 'Untukmu' ||
        _onlyFavorites ||
        _searchQuery.trim().isNotEmpty;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: topPad)),
        // 2 Horizontal Quick Action Cards: Lanjutkan | Komunitas / Credit
        SliverToBoxAdapter(
          child: SizedBox(
            height: 62,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              scrollDirection: Axis.horizontal,
              children: [
                _QuickActionCard(
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: latestDraft != null
                          ? Color(latestDraft.backgroundColorValue)
                          : StudioTheme.surfaceBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: StudioTheme.border),
                    ),
                    child: latestDraft != null
                        ? const Icon(
                            Icons.view_carousel_rounded,
                            size: 20,
                            color: StudioTheme.textPrimary,
                          )
                        : const Icon(
                            Icons.add_rounded,
                            size: 22,
                            color: StudioTheme.accent,
                          ),
                  ),
                  title: latestDraft != null ? 'Lanjutkan' : 'Buat Baru',
                  subtitle: latestDraft != null
                      ? '${latestDraft.slideCount} slide · ${latestDraft.layers.length} layer'
                      : 'Canvas kosong',
                  onTap: latestDraft != null
                      ? () => _openEditorWithProject(latestDraft)
                      : _createBlankProject,
                ),
                const SizedBox(width: 10),
                if (widget.authViewModel != null)
                  ListenableBuilder(
                    listenable: widget.authViewModel!,
                    builder: (context, _) {
                      final user = widget.authViewModel!.user;
                      return _QuickActionCard(
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: user != null
                                ? StudioTheme.accentSoft
                                : StudioTheme.surfaceBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: user != null
                                  ? StudioTheme.accent.withValues(alpha: 0.45)
                                  : StudioTheme.border,
                            ),
                          ),
                          child: Icon(
                            user != null
                                ? Icons.toll_rounded
                                : Icons.person_outline_rounded,
                            size: 22,
                            color: user != null
                                ? StudioTheme.accent
                                : StudioTheme.textPrimary,
                          ),
                        ),
                        title: user != null ? '${user.creditBalance} Credit' : 'Akun Studio',
                        subtitle: user != null
                            ? user.displayName
                            : 'Masuk · +100 credit',
                        onTap: _openAuthOrProfile,
                      );
                    },
                  ),
                const SizedBox(width: 10),
                _QuickActionCard(
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: StudioTheme.surfaceBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: StudioTheme.border),
                    ),
                    child: const Icon(
                      Icons.storefront_outlined,
                      size: 21,
                      color: StudioTheme.textPrimary,
                    ),
                  ),
                  title: 'Komunitas',
                  subtitle: 'Template kreator',
                  onTap: () {
                    setState(() {
                      _navIndex = 1;
                      _templateSubTab = 1;
                    });
                    if (_communityTemplates.isEmpty && !_isLoadingCommunity) {
                      _loadCommunityTemplates();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        // Horizontal Filter Chips Row
        SliverToBoxAdapter(
          child: SizedBox(
            height: 36,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              scrollDirection: Axis.horizontal,
              itemCount: _homeChips.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedChip = 'Semua';
                        _onlyFavorites = false;
                      });
                    },
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 44,
                      decoration: BoxDecoration(
                        color: StudioTheme.panelBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: StudioTheme.border),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        size: 18,
                        color: StudioTheme.textPrimary,
                      ),
                    ),
                  );
                }

                final chip = _homeChips[index - 1];
                final isActive = chip == _selectedChip;
                return InkWell(
                  onTap: () => setState(() => _selectedChip = chip),
                  borderRadius: BorderRadius.circular(999),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isActive ? Colors.white : StudioTheme.panelBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isActive ? Colors.white : StudioTheme.border,
                      ),
                    ),
                    child: Text(
                      chip,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isActive
                            ? const Color(0xFF121214)
                            : StudioTheme.textPrimary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 18)),
        if (isFiltering) ...[
          if (filtered.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 100),
                  child: Text(
                    'Tidak ada template yang cocok.',
                    style: TextStyle(color: StudioTheme.textSecondary),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 110),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final tpl = filtered[i];
                    return _ScrlTemplateCard(
                      template: tpl,
                      isFavorite: _favoriteIds.contains(tpl.id),
                      onFavoriteTap: () => _toggleFavorite(tpl.id),
                      onTap: () => _openTemplate(tpl),
                    );
                  },
                  childCount: filtered.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.74,
                ),
              ),
            ),
        ] else ...[
          _buildCarouselSection(
            title: 'Musim Perayaan',
            subtitle: 'Momen yang layak dibagikan',
            templates: festive,
            onSeeAll: () => setState(() => _selectedChip = 'Recap'),
          ),
          _buildCarouselSection(
            title: 'Recap: Analog',
            subtitle: 'Gaya polaroid, gingham & kertas grid',
            templates: analog,
            onSeeAll: () => setState(() => _selectedChip = 'Scrapbook'),
          ),
          _buildCarouselSection(
            title: 'Bisnis & Editorial',
            subtitle: 'Promo, katalog produk & edukasi',
            templates: business,
            onSeeAll: () => setState(() => _selectedChip = 'Bisnis'),
          ),
          _buildCarouselSection(
            title: 'Story & Travel',
            subtitle: 'Cerita vertikal & nuansa sinematik',
            templates: travelStory,
            onSeeAll: () => setState(() => _selectedChip = 'Story'),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 105)),
        ],
      ],
    );
  }

  Widget _buildCarouselSection({
    required String title,
    required String subtitle,
    required List<CarouselTemplate> templates,
    required VoidCallback onSeeAll,
  }) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onSeeAll,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                              color: StudioTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: StudioTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: StudioTheme.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 236,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                scrollDirection: Axis.horizontal,
                itemCount: templates.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final tpl = templates[index];
                  return SizedBox(
                    width: 170,
                    child: _ScrlTemplateCard(
                      template: tpl,
                      isFavorite: _favoriteIds.contains(tpl.id),
                      onFavoriteTap: () => _toggleFavorite(tpl.id),
                      onTap: () => _openTemplate(tpl),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplatesDirectory(List<CarouselTemplate> filtered) {
    final topPad = _showSearch ? 118.0 : 64.0;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: topPad)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: StudioTheme.panelBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: StudioTheme.border),
              ),
              child: Row(
                children: [
                  _SubTabPill(
                    label: 'Bawaan (${CarouselTemplate.presets.length})',
                    isActive: _templateSubTab == 0,
                    onTap: () => setState(() => _templateSubTab = 0),
                  ),
                  _SubTabPill(
                    label: 'Komunitas',
                    isActive: _templateSubTab == 1,
                    onTap: () {
                      setState(() => _templateSubTab = 1);
                      if (_communityTemplates.isEmpty && !_isLoadingCommunity) {
                        _loadCommunityTemplates();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_templateSubTab == 0)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 110),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final tpl = filtered[i];
                  return _ScrlTemplateCard(
                    template: tpl,
                    isFavorite: _favoriteIds.contains(tpl.id),
                    onFavoriteTap: () => _toggleFavorite(tpl.id),
                    onTap: () => _openTemplate(tpl),
                  );
                },
                childCount: filtered.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.74,
              ),
            ),
          )
        else ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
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
                          setState(() => _communityPriceFilter = item.$1);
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
                                ? Colors.white
                                : StudioTheme.panelBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: _communityPriceFilter == item.$1
                                  ? Colors.white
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
                                  : StudioTheme.textPrimary,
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
          if (_isLoadingCommunity)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: StudioTheme.accent),
              ),
            )
          else if (_communityError != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 100),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 40,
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
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _loadCommunityTemplates,
                        icon: const Icon(Icons.refresh_rounded, size: 16),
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
                  padding: EdgeInsets.only(bottom: 100),
                  child: Text(
                    'Belum ada template komunitas.\nPublish kreasimu dari editor!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: StudioTheme.textSecondary),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 110),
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
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.74,
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildProjectsView() {
    final topPad = _showSearch ? 118.0 : 68.0;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: topPad)),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              'Proyek Saya',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: StudioTheme.textPrimary,
              ),
            ),
          ),
        ),
        if (_isLoadingDrafts)
          const SliverFillRemaining(
            child: Center(
              child: CircularProgressIndicator(color: StudioTheme.accent),
            ),
          )
        else if (_drafts.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 100),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.folder_open_rounded,
                      size: 46,
                      color: StudioTheme.textSecondary,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Belum ada proyek tersimpan',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: StudioTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Ketuk + di kanan bawah untuk membuat carousel baru.',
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
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 110),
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
    );
  }

  Widget _buildBottomDock() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: const Color(0xE81C1D22),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: StudioTheme.pillBorder, width: 0.7),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x99000000),
                  blurRadius: 24,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                _NavDockItem(
                  icon: Icons.home_rounded,
                  label: 'Beranda',
                  isActive: _navIndex == 0,
                  onTap: () => setState(() => _navIndex = 0),
                ),
                _NavDockItem(
                  icon: Icons.grid_view_rounded,
                  label: 'Template',
                  isActive: _navIndex == 1,
                  onTap: () => setState(() => _navIndex = 1),
                ),
                _NavDockItem(
                  icon: Icons.folder_outlined,
                  label: 'Proyek',
                  isActive: _navIndex == 2,
                  onTap: () => setState(() => _navIndex = 2),
                ),
                _NavDockItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Profil',
                  isActive: false,
                  onTap: _openAuthOrProfile,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: const Color(0xE81C1D22),
          shape: const CircleBorder(
            side: BorderSide(color: StudioTheme.pillBorder, width: 0.7),
          ),
          elevation: 10,
          shadowColor: Colors.black87,
          child: InkWell(
            onTap: _createBlankProject,
            customBorder: const CircleBorder(),
            child: const SizedBox(
              width: 60,
              height: 60,
              child: Icon(Icons.add_rounded, size: 28, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconColor = StudioTheme.textPrimary,
  });

  final IconData icon;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: StudioTheme.pillBg,
        shape: const CircleBorder(
          side: BorderSide(color: StudioTheme.pillBorder, width: 0.7),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 22, color: iconColor),
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: StudioTheme.panelBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: StudioTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            leading,
            const SizedBox(width: 10),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: StudioTheme.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: StudioTheme.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

class _NavDockItem extends StatelessWidget {
  const _NavDockItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: isActive ? const Color(0x30FFFFFF) : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: isActive ? Colors.white : StudioTheme.textSecondary,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? Colors.white : StudioTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubTabPill extends StatelessWidget {
  const _SubTabPill({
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

/// Full-bleed SCRL-style template card with heart toggle and overlaid photo/slide pills.
class _ScrlTemplateCard extends StatelessWidget {
  const _ScrlTemplateCard({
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
              if (pattern != StudioBackgroundPattern.none)
                CustomPaint(
                  painter: BackgroundPatternPainter(
                    pattern: pattern,
                    scale: 0.65,
                  ),
                ),
              // Real photo collage preview inside card
              if (samples.length >= 2)
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 14, 10, 32),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 4,
                        left: 4,
                        width: 90,
                        height: 112,
                        child: Transform.rotate(
                          angle: -0.07,
                          child: _CardPolaroid(asset: samples[0]),
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        width: 96,
                        height: 116,
                        child: Transform.rotate(
                          angle: 0.06,
                          child: _CardPolaroid(asset: samples[1]),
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
              // Bottom vignette for crisp pills
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 54,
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
              // Top-right favorite heart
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
              // Bottom-left photo + slide count pills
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
            ],
          ),
        ),
      ),
    );
  }
}

class _CardPolaroid extends StatelessWidget {
  const _CardPolaroid({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: Color(0xFFFCFBF7),
        boxShadow: [
          BoxShadow(
            color: Color(0x3D000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Image.asset(asset, fit: BoxFit.cover),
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
