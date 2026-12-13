import 'dart:convert';
import 'dart:isolate';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/settings/settings_provider.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

const List<String> codexCategories = [
  'items',
  'monsters',
  'bosses',
  'raids',
  'followers',
  'spells',
  'buildings',
  'dungeons',
  'classes',
];

class CodexSyncProgress {
  const CodexSyncProgress({
    this.running = false,
    this.percent = 0,
    this.currentCategory = '',
    this.statusText = '',
    this.completedTasks = 0,
    this.totalTasks = 0,
    this.error,
  });

  final bool running;
  final int percent;
  final String currentCategory;
  final String statusText;
  final int completedTasks;
  final int totalTasks;
  final String? error;
}

class CodexUpdateStatus {
  const CodexUpdateStatus({
    required this.hasUpdate,
    required this.liveCount,
    required this.currentCount,
    required this.newCount,
    required this.lastChecked,
    this.error,
  });

  final bool hasUpdate;
  final int liveCount;
  final int currentCount;
  final int newCount;
  final String lastChecked;
  final String? error;
}

class CodexState {
  const CodexState({
    this.initialized = false,
    this.totalCount = 0,
    this.lastSync,
    this.isCustomData = false,
    this.syncProgress = const CodexSyncProgress(),
    this.updateStatus,
    this.updateBannerDismissed = false,
  });

  final bool initialized;
  final int totalCount;
  final String? lastSync;
  final bool isCustomData;
  final CodexSyncProgress syncProgress;
  final CodexUpdateStatus? updateStatus;
  final bool updateBannerDismissed;

  CodexState copyWith({
    bool? initialized,
    int? totalCount,
    String? lastSync,
    bool? isCustomData,
    CodexSyncProgress? syncProgress,
    CodexUpdateStatus? updateStatus,
    bool? updateBannerDismissed,
  }) {
    return CodexState(
      initialized: initialized ?? this.initialized,
      totalCount: totalCount ?? this.totalCount,
      lastSync: lastSync ?? this.lastSync,
      isCustomData: isCustomData ?? this.isCustomData,
      syncProgress: syncProgress ?? this.syncProgress,
      updateStatus: updateStatus ?? this.updateStatus,
      updateBannerDismissed: updateBannerDismissed ?? this.updateBannerDismissed,
    );
  }
}

/// Pure helper: decodes `codex-items.json` inside a background Isolate.
List<Map<String, dynamic>> _decodeCodexJsonIsolate(String rawJson) {
  final decoded = jsonDecode(rawJson);
  if (decoded is! List) return const [];
  return decoded.cast<Map<String, dynamic>>();
}

/// Pure helper: extracts `<script id="codex-bootstrap" type="application/json">` from PlayOrna HTML.
Map<String, dynamic>? extractCodexBootstrapJson(String html) {
  const startTag = '<script id="codex-bootstrap" type="application/json">';
  final idx = html.indexOf(startTag);
  if (idx == -1) return null;
  final endIdx = html.indexOf('</script>', idx);
  if (endIdx == -1) return null;
  final jsonStr = html.substring(idx + startTag.length, endIdx);
  return jsonDecode(jsonStr) as Map<String, dynamic>;
}

/// Pure helper: extracts exact page count from PlayOrna's `codex-bootstrap` JSON (`pages` key).
int extractBootstrapPageCount(Map<String, dynamic>? bootstrap) {
  if (bootstrap == null) return 1;
  final raw = bootstrap['pages'] ?? bootstrap['total_pages'];
  if (raw is num && raw.toInt() > 0) return raw.toInt();
  return 1;
}

/// Pure helper: deduces subcategory from official `item-subcategories.json` slug map.
String? deduceSubcategory(
  Map<String, dynamic> entry,
  Map<String, String> officialSubcategories,
) {
  final existing = entry['subcategory']?.toString();
  if (existing != null && existing.isNotEmpty) return existing;

  final url = (entry['officialUrl'] ?? entry['url'] ?? '').toString();
  if (url.isNotEmpty) {
    final segments = url.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.isNotEmpty) {
      final slug = segments.last.toLowerCase();
      if (officialSubcategories.containsKey(slug)) {
        return officialSubcategories[slug];
      }
    }
  }
  final nameEn = (entry['nameEn'] ?? entry['name'] ?? '').toString().toLowerCase();
  final slugFromName = nameEn
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return officialSubcategories[slugFromName];
}

/// Pure helper: merges ES + EN live PlayOrna results with existing enriched local data
/// so `itemStats`, `droppedBy`, `drops`, `upgradeMaterials`, `skills`, `facts`, etc. are preserved.
List<Map<String, dynamic>> mergePlayOrnaEntries({
  required Map<String, Map<String, dynamic>> esEntries,
  required Map<String, Map<String, dynamic>> enEntries,
  required Map<String, Map<String, dynamic>> existingByKey,
  required Map<String, String> officialSubcategories,
}) {
  final allKeys = <String>{...esEntries.keys, ...enEntries.keys};
  final merged = <Map<String, dynamic>>[];

  for (final key in allKeys) {
    final es = esEntries[key];
    final en = enEntries[key];
    final base = es ?? en!;

    final category = (base['category'] ?? 'items').toString();
    final rawUrl = (base['url'] ?? '').toString();
    final officialUrl = rawUrl.startsWith('http')
        ? rawUrl
        : (rawUrl.isNotEmpty ? 'https://playorna.com$rawUrl' : 'https://playorna.com/codex/');

    var icon = (base['sprite'] ?? base['icon'] ?? '').toString();
    if (icon.isNotEmpty && !icon.startsWith('http') && !icon.startsWith('assets/')) {
      icon = icon.startsWith('/') ? 'https://playorna.com$icon' : 'https://playorna.com/$icon';
    }

    final nameEs = (es?['name'] ?? '').toString().trim();
    final nameEn = (en?['name'] ?? '').toString().trim();
    final name = nameEs.isNotEmpty ? nameEs : (nameEn.isNotEmpty ? nameEn : 'Desconocido');

    final descEs = (es?['description'] ?? '').toString().trim();
    final descEn = (en?['description'] ?? '').toString().trim();

    final baseId = (base['id'] ?? key).toString();
    final existing = existingByKey[baseId] ??
        existingByKey[officialUrl] ??
        (nameEn.isNotEmpty ? existingByKey[nameEn.toLowerCase()] : null) ??
        existingByKey[name.toLowerCase()];

    final entry = <String, dynamic>{
      if (existing != null) ...existing,
      'id': existing?['id'] ?? baseId,
      'name': name,
      'nameEs': nameEs.isNotEmpty ? nameEs : (existing?['nameEs'] ?? name),
      'nameEn': nameEn.isNotEmpty ? nameEn : (existing?['nameEn'] ?? name),
      'category': category,
      'tier': (base['tier'] is num) ? (base['tier'] as num).toInt() : (existing?['tier'] ?? 0),
      'icon': (existing?['icon']?.toString().startsWith('assets/') == true)
          ? existing!['icon']
          : (icon.isNotEmpty ? icon : (existing?['icon'] ?? '')),
      'type': existing?['type'] ??
          (category.isNotEmpty
              ? '${category[0].toUpperCase()}${category.substring(1)}'
              : 'Items'),
      'description': descEs.isNotEmpty
          ? descEs
          : (descEn.isNotEmpty ? descEn : (existing?['description'] ?? '')),
      'descriptionEs': descEs.isNotEmpty ? descEs : (existing?['descriptionEs'] ?? ''),
      'descriptionEn': descEn.isNotEmpty ? descEn : (existing?['descriptionEn'] ?? ''),
      'officialUrl': officialUrl,
    };

    final sub = deduceSubcategory(entry, officialSubcategories);
    if (sub != null && sub.isNotEmpty) {
      entry['subcategory'] = sub;
    }

    merged.add(entry);
  }
  return merged;
}

CodexEntriesCompanion _mapToCompanion(
  Map<String, dynamic> m,
  Map<String, String> officialSubcategories,
) {
  final id = (m['id'] ?? m['url'] ?? '${m['category']}-${m['name']}').toString();
  final name = (m['name'] ?? '').toString();
  final iconRaw = (m['icon'] ?? m['sprite'] ?? '').toString();
  final normalizedIcon = iconRaw.startsWith('http') || iconRaw.startsWith('assets/')
      ? iconRaw
      : (iconRaw.isNotEmpty ? 'assets/codex/$iconRaw' : '');
  final sub = deduceSubcategory(m, officialSubcategories);

  return CodexEntriesCompanion(
    id: Value(id),
    name: Value(name),
    nameEs: Value(m['nameEs']?.toString()),
    nameEn: Value(m['nameEn']?.toString()),
    category: Value((m['category'] ?? 'items').toString()),
    subcategory: Value(sub),
    tier: Value((m['tier'] is num) ? (m['tier'] as num).toInt() : 1),
    icon: Value(normalizedIcon),
    type: Value((m['type'] ?? '').toString()),
    rarity: Value(m['rarity']?.toString()),
    exotic: Value(m['exotic'] == true),
    arisen: Value(m['arisen'] == true),
    description: Value(
      m['descriptionEs']?.toString().isNotEmpty == true
          ? m['descriptionEs'].toString()
          : m['description']?.toString(),
    ),
    officialUrl: Value(m['officialUrl']?.toString() ?? m['url']?.toString()),
    rawJson: Value(jsonEncode(m)),
  );
}

class CodexNotifier extends Notifier<CodexState> {
  late final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 12),
      headers: const {
        'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
      },
    ),
  );

  Map<String, String>? _subcategoriesCache;

  @override
  CodexState build() {
    ref.onDispose(_dio.close);
    Future.microtask(_initDatabase);
    return const CodexState();
  }

  Future<Map<String, String>> _loadOfficialSubcategories() async {
    if (_subcategoriesCache != null) return _subcategoriesCache!;
    try {
      final raw = await rootBundle.loadString('assets/data/item-subcategories.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _subcategoriesCache = decoded.map((k, v) => MapEntry(k.toLowerCase(), v.toString()));
    } catch (_) {
      _subcategoriesCache = const {};
    }
    return _subcategoriesCache!;
  }

  Future<void> _initDatabase() async {
    final db = ref.read(appDatabaseProvider);
    var count = await db.countCodexEntries();
    if (count == 0) {
      await _seedFromBundledAssets();
      count = await db.countCodexEntries();
    }
    final lastSync = await db.getMetaValue('lastSync');
    final isCustom = (await db.getMetaValue('isCustom')) == '1';
    state = state.copyWith(
      initialized: true,
      totalCount: count,
      lastSync: lastSync,
      isCustomData: isCustom,
    );

    // Non-blocking background update check (matching codex.service.ts)
    Future<void>.delayed(const Duration(seconds: 3), () {
      checkForUpdates().catchError((_) => null);
    });
  }

  Future<void> _seedFromBundledAssets() async {
    final db = ref.read(appDatabaseProvider);
    final subs = await _loadOfficialSubcategories();
    final raw = await rootBundle.loadString('assets/data/codex-items.json');
    final list = await Isolate.run(() => _decodeCodexJsonIsolate(raw));
    final companions = list.map((m) => _mapToCompanion(m, subs)).toList();
    await db.replaceAllCodexEntries(
      companions,
      lastSyncIso: DateTime.now().toIso8601String(),
      isCustom: false,
    );
  }

  void dismissUpdateBanner() {
    state = state.copyWith(updateBannerDismissed: true);
  }

  Future<CodexUpdateStatus?> checkForUpdates() async {
    final currentCount = state.totalCount;
    final nowIso = DateTime.now().toIso8601String();
    try {
      var liveTotal = 0;
      await Future.wait(
        codexCategories.map((cat) async {
          try {
            final html = await _fetchPageHtml(cat, 1, 'es');
            final data = await Isolate.run(() => extractCodexBootstrapJson(html));
            if (data != null) {
              final count = data['count'];
              if (count is num) {
                liveTotal += count.toInt();
              } else {
                final pages = extractBootstrapPageCount(data);
                final perPage = (data['results'] as List<dynamic>? ?? const []).length;
                liveTotal += pages * perPage;
              }
            }
          } catch (_) {}
        }),
      );

      if (liveTotal == 0) return null;
      final hasUpdate = liveTotal > currentCount;
      final status = CodexUpdateStatus(
        hasUpdate: hasUpdate,
        liveCount: liveTotal,
        currentCount: currentCount,
        newCount: hasUpdate ? (liveTotal - currentCount) : 0,
        lastChecked: nowIso,
      );
      state = state.copyWith(updateStatus: status);
      return status;
    } catch (_) {
      return null;
    }
  }

  Future<void> resetToDefault() async {
    state = state.copyWith(
      syncProgress: const CodexSyncProgress(
        running: true,
        percent: 50,
        statusText: 'Restaurando códice local...',
      ),
    );
    await _seedFromBundledAssets();
    final db = ref.read(appDatabaseProvider);
    final count = await db.countCodexEntries();
    state = state.copyWith(
      totalCount: count,
      isCustomData: false,
      lastSync: DateTime.now().toIso8601String(),
      syncProgress: CodexSyncProgress(
        running: false,
        percent: 100,
        statusText: 'Códice local restaurado ($count entradas)',
      ),
    );
  }

  Future<void> syncFromPlayOrna() async {
    if (state.syncProgress.running) return;
    final selectedLang = ref.read(settingsProvider).lang;
    final primaryLang = selectedLang.isNotEmpty ? selectedLang : 'es';
    final db = ref.read(appDatabaseProvider);
    final officialSubs = await _loadOfficialSubcategories();

    state = state.copyWith(
      syncProgress: const CodexSyncProgress(
        running: true,
        percent: 2,
        currentCategory: 'Iniciando',
        statusText: 'Conectando con PlayOrna Codex...',
      ),
    );

    try {
      // 1. Fetch page 1 of every category to read exact `pages` count
      final esMap = <String, Map<String, dynamic>>{};
      final enMap = <String, Map<String, dynamic>>{};
      final queue = <({String cat, int page, String lang, int totalPages})>[];

      final page1Futures = codexCategories.map((cat) async {
        final html = await _fetchPageHtml(cat, 1, primaryLang);
        final data = await Isolate.run(() => extractCodexBootstrapJson(html));
        return (cat: cat, data: data);
      });
      final page1Results = await Future.wait(page1Futures);

      for (final res in page1Results) {
        final pages = extractBootstrapPageCount(res.data);
        final results = (res.data?['results'] as List<dynamic>? ?? const []);
        for (final item in results) {
          if (item is Map<String, dynamic>) {
            item['category'] = res.cat;
            final key = (item['url'] ?? '${res.cat}-${item['id'] ?? item['name']}').toString();
            esMap[key] = item;
          }
        }
        for (var p = 2; p <= pages; p++) {
          queue.add((cat: res.cat, page: p, lang: primaryLang, totalPages: pages));
        }
        if (!primaryLang.startsWith('en')) {
          for (var p = 1; p <= pages; p++) {
            queue.add((cat: res.cat, page: p, lang: 'en', totalPages: pages));
          }
        }
      }

      // 2. Worker pool (4 concurrent requests)
      final totalTasks = queue.length;
      var completed = 0;
      var cursor = 0;

      Future<void> worker() async {
        while (cursor < queue.length) {
          final task = queue[cursor++];
          try {
            final html = await _fetchPageHtml(task.cat, task.page, task.lang);
            final data = await Isolate.run(() => extractCodexBootstrapJson(html));
            final results = (data?['results'] as List<dynamic>? ?? const []);
            for (final item in results) {
              if (item is Map<String, dynamic>) {
                item['category'] = task.cat;
                final key = (item['url'] ?? '${task.cat}-${item['id'] ?? item['name']}').toString();
                if (task.lang == 'en') {
                  enMap[key] = item;
                } else {
                  esMap[key] = item;
                }
              }
            }
          } catch (_) {}

          completed++;
          final pct = totalTasks == 0 ? 94 : (5 + (completed / totalTasks) * 89).round().clamp(5, 94);
          state = state.copyWith(
            syncProgress: CodexSyncProgress(
              running: true,
              percent: pct,
              currentCategory: task.cat,
              completedTasks: completed,
              totalTasks: totalTasks,
              statusText:
                  'Descargando ${task.cat} (${task.lang.toUpperCase()}) — pág. ${task.page}/${task.totalPages} [$completed/$totalTasks]',
            ),
          );
        }
      }

      await Future.wait(List.generate(4, (_) => worker()));

      if (esMap.isEmpty && enMap.isEmpty) {
        throw Exception('No se recibieron entradas desde PlayOrna.');
      }

      // 3. Preserve enriched local data (itemStats, droppedBy, upgradeMaterials, skills...)
      state = state.copyWith(
        syncProgress: const CodexSyncProgress(
          running: true,
          percent: 96,
          currentCategory: 'Procesando',
          statusText: 'Compilando y fusionando base de datos SQLite FTS5...',
        ),
      );

      final existingRows = await db.getAllEntries();
      final existingByKey = <String, Map<String, dynamic>>{};
      for (final row in existingRows) {
        try {
          final parsed = jsonDecode(row.rawJson) as Map<String, dynamic>;
          existingByKey[row.id] = parsed;
          if (row.officialUrl != null) existingByKey[row.officialUrl!] = parsed;
          if (row.nameEn != null) existingByKey[row.nameEn!.toLowerCase()] = parsed;
          existingByKey[row.name.toLowerCase()] = parsed;
        } catch (_) {}
      }

      final mergedList = mergePlayOrnaEntries(
        esEntries: esMap,
        enEntries: enMap,
        existingByKey: existingByKey,
        officialSubcategories: officialSubs,
      );

      final nowIso = DateTime.now().toIso8601String();
      final companions = mergedList.map((m) => _mapToCompanion(m, officialSubs)).toList();
      await db.replaceAllCodexEntries(companions, lastSyncIso: nowIso, isCustom: true);

      state = state.copyWith(
        totalCount: companions.length,
        lastSync: nowIso,
        isCustomData: true,
        updateBannerDismissed: true,
        syncProgress: CodexSyncProgress(
          running: false,
          percent: 100,
          statusText: '¡Sincronizado! ${companions.length} entradas guardadas en SQLite FTS5.',
        ),
      );
    } catch (e) {
      state = state.copyWith(
        syncProgress: CodexSyncProgress(
          running: false,
          percent: 0,
          statusText: 'Error al sincronizar',
          error: e.toString(),
        ),
      );
    }
  }

  Future<String> _fetchPageHtml(String category, int page, String lang) async {
    final url = 'https://playorna.com/codex/$category/?p=$page&lang=$lang';
    final resp = await _dio.get<String>(url);
    return resp.data ?? '';
  }
}

final codexProvider = NotifierProvider<CodexNotifier, CodexState>(
  CodexNotifier.new,
);
