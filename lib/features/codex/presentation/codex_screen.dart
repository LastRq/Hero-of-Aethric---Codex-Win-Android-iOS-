import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/database/app_database.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/theme/codex_theme.dart';
import '../../../shared/widgets/codex_shell.dart';
import '../../../shared/widgets/orna_sprite.dart';
import '../data/codex_provider.dart';

class _CodexCategoryMeta {
  const _CodexCategoryMeta({
    required this.id,
    required this.nameEs,
    required this.nameEn,
    required this.sprite,
  });

  final String id;
  final String nameEs;
  final String nameEn;
  final String sprite;
}

const List<_CodexCategoryMeta> _codexCategoriesMeta = [
  _CodexCategoryMeta(
    id: 'items',
    nameEs: 'Objetos & Equipo',
    nameEn: 'Items & Gear',
    sprite: 'https://playorna.com/static/img/weapons/blue_flame.png',
  ),
  _CodexCategoryMeta(
    id: 'monsters',
    nameEs: 'Monstruos',
    nameEn: 'Monsters',
    sprite: 'https://playorna.com/static/img/monsters/rat_man.png',
  ),
  _CodexCategoryMeta(
    id: 'bosses',
    nameEs: 'Jefes (Bosses)',
    nameEn: 'Bosses',
    sprite: 'https://playorna.com/static/img/bosses/minotaur.png',
  ),
  _CodexCategoryMeta(
    id: 'raids',
    nameEs: 'Asaltos (Raids)',
    nameEn: 'Raids',
    sprite: 'https://playorna.com/static/img/bosses/abaddon.png',
  ),
  _CodexCategoryMeta(
    id: 'followers',
    nameEs: 'Seguidores',
    nameEn: 'Followers',
    sprite: 'https://playorna.com/static/img/monsters/dog.png',
  ),
  _CodexCategoryMeta(
    id: 'spells',
    nameEs: 'Habilidades',
    nameEn: 'Skills & Spells',
    sprite: 'https://playorna.com/static/img/spells/arcane.png',
  ),
  _CodexCategoryMeta(
    id: 'buildings',
    nameEs: 'Edificios',
    nameEn: 'Buildings',
    sprite: 'https://playorna.com/static/img/shops/town_hall.png',
  ),
  _CodexCategoryMeta(
    id: 'dungeons',
    nameEs: 'Mazmorras',
    nameEn: 'Dungeons',
    sprite: 'https://playorna.com/static/img/shops/dragon_roost.png',
  ),
  _CodexCategoryMeta(
    id: 'classes',
    nameEs: 'Clases',
    nameEn: 'Classes',
    sprite: 'https://playorna.com/static/img/classes/mage/default_m.png',
  ),
];

class CodexScreen extends ConsumerStatefulWidget {
  const CodexScreen({
    super.key,
    this.initialItemQuery,
    this.initialCategory,
  });

  final String? initialItemQuery;
  final String? initialCategory;

  @override
  ConsumerState<CodexScreen> createState() => _CodexScreenState();
}

class _CodexScreenState extends ConsumerState<CodexScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _query = '';
  String _category = 'all';
  String _subcategory = 'all';
  int? _tier;
  bool _gridView = false;
  bool _handledInitialDeepLink = false;
  List<CodexEntry> _results = const [];
  List<String> _subcategories = const [];
  bool _loadingResults = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null && widget.initialCategory!.isNotEmpty) {
      _category = widget.initialCategory!;
    }
    if (widget.initialItemQuery != null && widget.initialItemQuery!.isNotEmpty) {
      _query = widget.initialItemQuery!;
      _searchCtrl.text = _query;
    }
    Future.microtask(() {
      _loadSubcategories();
      _runSearch();
    });
  }

  @override
  void didUpdateWidget(covariant CodexScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialItemQuery != oldWidget.initialItemQuery &&
        widget.initialItemQuery != null &&
        widget.initialItemQuery!.isNotEmpty) {
      _query = widget.initialItemQuery!;
      _searchCtrl.text = _query;
      _handledInitialDeepLink = false;
      _runSearch();
      _tryOpenDeepLinkedItem();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String v) {
    _query = v;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 120), _runSearch);
  }

  Future<void> _loadSubcategories() async {
    final db = ref.read(appDatabaseProvider);
    final subs = await db.getSubcategories(_category);
    if (mounted) {
      setState(() {
        _subcategories = subs;
        if (_subcategory != 'all' && !subs.contains(_subcategory)) {
          _subcategory = 'all';
        }
      });
    }
  }

  Future<void> _runSearch() async {
    if (!mounted) return;
    setState(() => _loadingResults = true);
    final db = ref.read(appDatabaseProvider);
    final items = await db.searchCodex(
      query: _query,
      category: _category,
      subcategory: _subcategory,
      tier: _tier,
      limit: 150,
    );
    if (mounted) {
      setState(() {
        _results = items;
        _loadingResults = false;
      });
    }
  }

  Future<void> _tryOpenDeepLinkedItem() async {
    if (_handledInitialDeepLink) return;
    final target = widget.initialItemQuery;
    if (target == null || target.trim().isEmpty) return;
    _handledInitialDeepLink = true;
    final db = ref.read(appDatabaseProvider);
    final found = await db.findEntryByNameOrId(target);
    if (found != null && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openDetailSheet(context, found, ref.read(settingsProvider).isEs);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    final isEs = ref.watch(settingsProvider.select((s) => s.isEs));
    final codexState = ref.watch(codexProvider);
    final isDesktop = MediaQuery.sizeOf(context).width >= 780;

    ref.listen<CodexState>(codexProvider, (prev, next) {
      if ((prev?.initialized != true && next.initialized) ||
          prev?.totalCount != next.totalCount) {
        _loadSubcategories();
        _runSearch();
      }
    });

    if (codexState.initialized && !_handledInitialDeepLink && widget.initialItemQuery != null) {
      _tryOpenDeepLinkedItem();
    }

    return Column(
      children: [
        CodexTopHeader(showQuickActions: false),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                children: [
                  // Search row
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: _onSearchChanged,
                            style: TextStyle(color: codex.textLight),
                            decoration: InputDecoration(
                              hintText: isEs
                                  ? '¿Qué buscas en el Códice? (${codexState.totalCount} entradas)...'
                                  : 'Search Codex (${codexState.totalCount} entries)...',
                              hintStyle: TextStyle(color: codex.textMuted, fontSize: 13),
                              prefixIcon: Icon(Icons.search, color: codex.gold),
                              suffixIcon: _query.isNotEmpty
                                  ? IconButton(
                                      icon: Icon(Icons.close, size: 18, color: codex.textMuted),
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        setState(() => _query = '');
                                        _runSearch();
                                      },
                                    )
                                  : null,
                              filled: true,
                              fillColor: codex.boxBg,
                              isDense: true,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: codex.lineColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: codex.gold),
                              ),
                            ),
                          ),
                        ),
                        if (!isDesktop) ...[
                          const SizedBox(width: 8),
                          IconButton.outlined(
                            tooltip: isEs ? 'Evaluar calidad (Assess)' : 'Assess item quality',
                            icon: Icon(Icons.analytics_outlined, color: codex.goldBright),
                            onPressed: () => context.push('/assess'),
                          ),
                          const SizedBox(width: 4),
                          IconButton.outlined(
                            tooltip: _gridView
                                ? (isEs ? 'Vista lista' : 'List view')
                                : (isEs ? 'Vista cuadrícula' : 'Grid view'),
                            icon: Icon(
                              _gridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
                              color: codex.gold,
                            ),
                            onPressed: () => setState(() => _gridView = !_gridView),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Update Available Banner
                  if (codexState.updateStatus?.hasUpdate == true &&
                      !codexState.updateBannerDismissed &&
                      !codexState.syncProgress.running)
                    Container(
                      margin: const EdgeInsets.fromLTRB(14, 4, 14, 4),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: codex.gold.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: codex.gold),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.auto_awesome, size: 18, color: codex.goldBright),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isEs
                                  ? '¡Contenido adicional disponible! Hay ${codexState.updateStatus!.newCount} nuevas entradas en PlayOrna.'
                                  : 'Additional content available! ${codexState.updateStatus!.newCount} new entries on PlayOrna.',
                              style: TextStyle(color: codex.textLight, fontSize: 12.5),
                            ),
                          ),
                          TextButton(
                            onPressed: () => ref.read(codexProvider.notifier).syncFromPlayOrna(),
                            child: Text(isEs ? 'Sincronizar' : 'Sync'),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, size: 16, color: codex.textMuted),
                            onPressed: () => ref.read(codexProvider.notifier).dismissUpdateBanner(),
                          ),
                        ],
                      ),
                    ),

                  // Live Sync Progress Banner
                  if (codexState.syncProgress.running)
                    Container(
                      margin: const EdgeInsets.fromLTRB(14, 4, 14, 6),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: codex.boxBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: codex.gold),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                codexState.syncProgress.statusText,
                                style: TextStyle(color: codex.textLight, fontSize: 12),
                              ),
                              Text(
                                '${codexState.syncProgress.percent}%',
                                style: TextStyle(color: codex.goldBright, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(
                            value: codexState.syncProgress.percent / 100,
                            color: codex.goldBright,
                          ),
                        ],
                      ),
                    ),

                  // Main Content Area (2 columns on Desktop, single column on Mobile)
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isDesktop)
                          SizedBox(
                            width: 215,
                            child: _buildDesktopSidebar(codex, isEs),
                          ),
                        Expanded(
                          child: Column(
                            children: [
                              if (!isDesktop) _buildMobileCategoryStrip(codex, isEs),
                              _buildFilterDropdownBar(codex, isEs),
                              Expanded(
                                child: !codexState.initialized
                                    ? Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            CircularProgressIndicator(color: codex.goldBright),
                                            const SizedBox(height: 12),
                                            Text(
                                              isEs
                                                  ? 'Indexando Codex local...'
                                                  : 'Indexing local Codex...',
                                              style: TextStyle(color: codex.textMuted),
                                            ),
                                          ],
                                        ),
                                      )
                                    : _loadingResults && _results.isEmpty
                                        ? Center(child: CircularProgressIndicator(color: codex.gold))
                                        : _results.isEmpty
                                            ? Center(
                                                child: Text(
                                                  isEs
                                                      ? 'No se encontraron entradas con estos filtros.'
                                                      : 'No entries match these filters.',
                                                  style: TextStyle(color: codex.textMuted),
                                                ),
                                              )
                                            : _gridView
                                                ? GridView.builder(
                                                    cacheExtent: 600,
                                                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 92),
                                                    gridDelegate:
                                                        const SliverGridDelegateWithMaxCrossAxisExtent(
                                                      maxCrossAxisExtent: 200,
                                                      childAspectRatio: 1.15,
                                                      crossAxisSpacing: 8,
                                                      mainAxisSpacing: 8,
                                                    ),
                                                    itemCount: _results.length,
                                                    itemBuilder: (context, i) => RepaintBoundary(
                                                      child: _buildGridCard(context, _results[i], codex, isEs),
                                                    ),
                                                  )
                                                : ListView.builder(
                                                    cacheExtent: 600,
                                                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 92),
                                                    itemCount: _results.length,
                                                    itemBuilder: (context, i) => RepaintBoundary(
                                                      child: _buildListCard(context, _results[i], codex, isEs),
                                                    ),
                                                  ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopSidebar(CodexThemeTokens codex, bool isEs) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 92),
      children: [
        _sidebarItem(
          label: isEs ? 'Evaluar (Assess)' : 'Assess Gear',
          icon: Icons.analytics_outlined,
          active: false,
          accent: true,
          codex: codex,
          onTap: () => context.push('/assess'),
        ),
        _sidebarItem(
          label: _gridView
              ? (isEs ? 'Vista: Cuadrícula' : 'View: Grid')
              : (isEs ? 'Vista: Lista' : 'View: List'),
          icon: _gridView ? Icons.grid_view_rounded : Icons.view_list_rounded,
          active: _gridView,
          accent: true,
          codex: codex,
          onTap: () => setState(() => _gridView = !_gridView),
        ),
        const SizedBox(height: 6),
        _sidebarItem(
          label: isEs ? 'Todo' : 'All',
          icon: Icons.auto_awesome_outlined,
          active: _category == 'all',
          codex: codex,
          onTap: () {
            setState(() {
              _category = 'all';
              _subcategory = 'all';
            });
            _loadSubcategories();
            _runSearch();
          },
        ),
        ..._codexCategoriesMeta.map((cat) {
          return _sidebarItem(
            label: isEs ? cat.nameEs : cat.nameEn,
            sprite: cat.sprite,
            active: _category == cat.id,
            codex: codex,
            onTap: () {
              setState(() {
                _category = cat.id;
                _subcategory = 'all';
              });
              _loadSubcategories();
              _runSearch();
            },
          );
        }),
      ],
    );
  }

  Widget _sidebarItem({
    required String label,
    IconData? icon,
    String? sprite,
    required bool active,
    bool accent = false,
    required CodexThemeTokens codex,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      decoration: BoxDecoration(
        color: active
            ? codex.gold.withValues(alpha: 0.22)
            : (accent ? codex.gold.withValues(alpha: 0.1) : codex.boxBg),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: active || accent ? codex.gold : codex.lineColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              if (sprite != null)
                OrnaSprite(path: sprite, size: 22)
              else
                Icon(icon, size: 18, color: active || accent ? codex.goldBright : codex.textMuted),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: active || accent ? FontWeight.w700 : FontWeight.w500,
                    color: active || accent ? codex.goldBright : codex.textLight,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileCategoryStrip(CodexThemeTokens codex, bool isEs) {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        children: [
          _catChip('all', isEs ? 'Todo' : 'All', codex),
          ..._codexCategoriesMeta.map(
            (c) => _catChip(c.id, isEs ? c.nameEs : c.nameEn, codex),
          ),
        ],
      ),
    );
  }

  Widget _catChip(String value, String label, CodexThemeTokens codex) {
    final selected = _category == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 11.5)),
        selected: selected,
        selectedColor: codex.gold.withValues(alpha: 0.28),
        backgroundColor: codex.boxBg,
        side: BorderSide(color: selected ? codex.gold : codex.lineColor),
        onSelected: (_) {
          setState(() {
            _category = value;
            _subcategory = 'all';
          });
          _loadSubcategories();
          _runSearch();
        },
      ),
    );
  }

  Widget _buildFilterDropdownBar(CodexThemeTokens codex, bool isEs) {
    final currentSub = _subcategories.contains(_subcategory) ? _subcategory : 'all';
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
      child: Wrap(
        spacing: 10,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Tier dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: codex.boxBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: codex.lineColor),
            ),
            child: DropdownButton<int?>(
              value: _tier,
              dropdownColor: codex.boxBg,
              underline: const SizedBox.shrink(),
              style: TextStyle(color: codex.goldBright, fontSize: 12.5, fontWeight: FontWeight.w700),
              items: [
                DropdownMenuItem<int?>(
                  value: null,
                  child: Text(isEs ? 'Todos los Tiers' : 'All Tiers'),
                ),
                ...List.generate(
                  10,
                  (i) => DropdownMenuItem<int?>(value: i + 1, child: Text('★ Tier ${i + 1}')),
                ),
              ],
              onChanged: (v) {
                setState(() => _tier = v);
                _runSearch();
              },
            ),
          ),

          // Subcategory dropdown (cached)
          if (_subcategories.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: codex.boxBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: codex.lineColor),
              ),
              child: DropdownButton<String>(
                value: currentSub,
                dropdownColor: codex.boxBg,
                underline: const SizedBox.shrink(),
                style: TextStyle(color: codex.textLight, fontSize: 12.5),
                items: [
                  DropdownMenuItem(
                    value: 'all',
                    child: Text(isEs ? 'Todas las subcategorías' : 'All subcategories'),
                  ),
                  ..._subcategories.map((s) => DropdownMenuItem(value: s, child: Text(s))),
                ],
                onChanged: (v) {
                  setState(() => _subcategory = v ?? 'all');
                  _runSearch();
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildListCard(
    BuildContext context,
    CodexEntry entry,
    CodexThemeTokens codex,
    bool isEs,
  ) {
    final title = isEs
        ? (entry.nameEs?.isNotEmpty == true ? entry.nameEs! : entry.name)
        : (entry.nameEn?.isNotEmpty == true ? entry.nameEn! : entry.name);
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      decoration: BoxDecoration(
        color: codex.boxBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: codex.lineColor),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
        onTap: () => _openDetailSheet(context, entry, isEs),
        leading: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: codex.pillBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: codex.lineColor),
          ),
          child: OrnaSprite(path: entry.icon, size: 28),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(color: codex.textLight, fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ),
            if (entry.exotic)
              _miniTag('EXOTIC', Colors.purpleAccent)
            else if (entry.arisen)
              _miniTag('ARISEN', Colors.amber),
          ],
        ),
        subtitle: Text(
          '★${entry.tier} · ${entry.category}${entry.subcategory != null ? ' · ${entry.subcategory}' : ''}',
          style: TextStyle(color: codex.textMuted, fontSize: 12),
        ),
        trailing: Icon(Icons.chevron_right, color: codex.gold),
      ),
      ),
    );
  }

  Widget _buildGridCard(
    BuildContext context,
    CodexEntry entry,
    CodexThemeTokens codex,
    bool isEs,
  ) {
    final title = isEs
        ? (entry.nameEs?.isNotEmpty == true ? entry.nameEs! : entry.name)
        : (entry.nameEn?.isNotEmpty == true ? entry.nameEn! : entry.name);
    return InkWell(
      onTap: () => _openDetailSheet(context, entry, isEs),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: codex.boxBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: codex.lineColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OrnaSprite(path: entry.icon, size: 36),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: codex.textLight, fontWeight: FontWeight.w600, fontSize: 12.5),
            ),
            const SizedBox(height: 4),
            Text(
              '★${entry.tier} · ${entry.subcategory ?? entry.category}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: codex.gold, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniTag(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }

  Future<void> _openDetailSheet(BuildContext context, CodexEntry entry, bool isEs) async {
    final codex = context.codex;
    final raw = jsonDecode(entry.rawJson) as Map<String, dynamic>;
    final itemStats = (raw['itemStats'] as Map<String, dynamic>?) ?? const {};
    final facts = (raw['facts'] as List<dynamic>?) ?? const [];
    final title = isEs
        ? (entry.nameEs?.isNotEmpty == true ? entry.nameEs! : entry.name)
        : (entry.nameEn?.isNotEmpty == true ? entry.nameEn! : entry.name);
    final desc = isEs
        ? (raw['descriptionEs']?.toString() ?? entry.description ?? '')
        : (raw['descriptionEn']?.toString() ?? entry.description ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: codex.boxBg,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        side: BorderSide(color: codex.lineColor),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.92,
          builder: (_, scrollCtrl) {
            return ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: codex.pillBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: codex.lineColor),
                      ),
                      child: OrnaSprite(path: entry.icon, size: 44),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontFamily: 'Cinzel',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: codex.goldBright,
                            ),
                          ),
                          Text(
                            '★${entry.tier} · ${entry.category.toUpperCase()}${entry.subcategory != null ? ' · ${entry.subcategory}' : ''}',
                            style: TextStyle(color: codex.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (desc.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(desc, style: TextStyle(color: codex.textLight, height: 1.4)),
                ],
                if (facts.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: facts.whereType<Map<String, dynamic>>().map((f) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: codex.pillBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: codex.lineColor),
                        ),
                        child: Text(
                          '${f['label']}: ${f['value']}',
                          style: TextStyle(color: codex.textMuted, fontSize: 12),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                if (itemStats.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    isEs ? 'ESTADÍSTICAS BASE' : 'BASE STATS',
                    style: TextStyle(
                      fontFamily: 'Cinzel',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: codex.gold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: itemStats.entries.map((e) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: codex.pillBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: codex.lineColor),
                        ),
                        child: Text(
                          '${e.key}: ${e.value}',
                          style: TextStyle(color: codex.textLight, fontSize: 12.5),
                        ),
                      );
                    }).toList(),
                  ),
                ],

                // Clickable relational sections
                ..._buildSubItemSection(ctx, isEs ? 'SOLTADO POR' : 'DROPPED BY', raw['droppedBy'], codex, isEs),
                ..._buildSubItemSection(ctx, isEs ? 'BOTÍN (DROPS)' : 'DROPS', raw['drops'], codex, isEs),
                ..._buildSubItemSection(ctx, isEs ? 'MATERIALES DE MEJORA' : 'UPGRADE MATERIALS', raw['upgradeMaterials'], codex, isEs),
                ..._buildSubItemSection(ctx, isEs ? 'HABILIDADES' : 'SKILLS', raw['skills'], codex, isEs),
                ..._buildSubItemSection(ctx, isEs ? 'CAUSA / OTORGA' : 'CAUSES / GIVES', [
                  ...(raw['causes'] as List<dynamic>? ?? const []),
                  ...(raw['gives'] as List<dynamic>? ?? const []),
                ], codex, isEs),
                ..._buildSubItemSection(ctx, isEs ? 'APRENDIDO POR' : 'LEARNED BY', raw['learnedBy'], codex, isEs),

                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (entry.subcategory == 'material')
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          final matName = Uri.encodeComponent(entry.nameEn ?? entry.name);
                          context.push('/proofs?material=$matName');
                        },
                        icon: const Icon(Icons.calculate_outlined, size: 17),
                        label: Text(isEs ? 'Calcular Pruebas' : 'Calculate Proofs'),
                      ),
                    if (entry.officialUrl?.isNotEmpty == true)
                      FilledButton.icon(
                        onPressed: () {
                          final uri = Uri.tryParse(entry.officialUrl!);
                          if (uri != null) launchUrl(uri, mode: LaunchMode.externalApplication);
                        },
                        icon: const Icon(Icons.open_in_new, size: 17),
                        label: Text(isEs ? 'PlayOrna Codex' : 'PlayOrna Codex'),
                      ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  List<Widget> _buildSubItemSection(
    BuildContext sheetCtx,
    String heading,
    dynamic rawList,
    CodexThemeTokens codex,
    bool isEs,
  ) {
    if (rawList is! List || rawList.isEmpty) return const [];
    final items = rawList.whereType<Map<String, dynamic>>().toList();
    if (items.isEmpty) return const [];

    return [
      const SizedBox(height: 14),
      Text(
        '$heading (${items.length})',
        style: TextStyle(
          fontFamily: 'Cinzel',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: codex.gold,
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: items.take(30).map((sub) {
          final subName = (sub['name'] ?? '').toString();
          final sprite = (sub['sprite'] ?? '').toString();
          final tier = sub['tier'];
          return ActionChip(
            backgroundColor: codex.pillBg,
            side: BorderSide(color: codex.lineColor),
            avatar: sprite.isNotEmpty ? OrnaSprite(path: sprite, size: 18) : null,
            label: Text(
              tier != null ? '$subName (★$tier)' : subName,
              style: TextStyle(color: codex.textLight, fontSize: 12),
            ),
            onPressed: () async {
              final db = ref.read(appDatabaseProvider);
              final target = await db.findEntryByNameOrId(subName);
              if (target != null && sheetCtx.mounted) {
                Navigator.of(sheetCtx).pop();
                if (mounted) _openDetailSheet(context, target, isEs);
              }
            },
          );
        }).toList(),
      ),
    ];
  }
}
