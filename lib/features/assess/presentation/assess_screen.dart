import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/theme/codex_theme.dart';
import '../../../shared/widgets/codex_shell.dart';
import '../../../shared/widgets/orna_sprite.dart';
import '../../codex/data/codex_provider.dart';

class AssessStatDef {
  const AssessStatDef({
    required this.key,
    required this.canon,
    required this.label,
    required this.base,
    required this.percent,
  });

  final String key;
  final String canon;
  final String label;
  final double base;
  final bool percent;
}

class AssessStatInput {
  const AssessStatInput({
    required this.label,
    required this.baseValue,
    this.enteredValue,
  });

  final String label;
  final double baseValue;
  final double? enteredValue;
}

class AssessQualityResult {
  const AssessQualityResult({
    required this.percent,
    required this.tierLabel,
    required this.tierColor,
    required this.outOfRange,
  });

  final double percent;
  final String tierLabel;
  final Color tierColor;
  final bool outOfRange;
}

class AssessableItem {
  const AssessableItem({
    required this.id,
    required this.name,
    required this.tier,
    required this.icon,
    required this.stats,
    required this.search,
  });

  final String id;
  final String name;
  final int tier;
  final String icon;
  final List<AssessStatDef> stats;
  final String search;
}

class AssessRowState {
  AssessRowState({required this.level, required this.values});

  int level;
  Map<String, double?> values;

  Map<String, dynamic> toJson() => {'level': level, 'values': values};
}

class EvaluatedItemState {
  EvaluatedItemState({required this.item, required this.rows});

  final AssessableItem item;
  final List<AssessRowState> rows;
}

const Map<String, ({String canon, String label})> _statAliases = {
  'ataque': (canon: 'attack', label: 'Ataque'),
  'attack': (canon: 'attack', label: 'Ataque'),
  'magia': (canon: 'magic', label: 'Magia'),
  'magic': (canon: 'magic', label: 'Magia'),
  'defensa': (canon: 'defense', label: 'Defensa'),
  'defense': (canon: 'defense', label: 'Defensa'),
  'resistencia': (canon: 'resistance', label: 'Resistencia'),
  'resistance': (canon: 'resistance', label: 'Resistencia'),
  'destreza': (canon: 'dexterity', label: 'Destreza'),
  'dexterity': (canon: 'dexterity', label: 'Destreza'),
  'ps': (canon: 'hp', label: 'PS'),
  'hp': (canon: 'hp', label: 'PS'),
  'mana': (canon: 'mana', label: 'Maná'),
  'guardia': (canon: 'ward', label: 'Guardia'),
  'ward': (canon: 'ward', label: 'Guardia'),
  'prevision': (canon: 'foresight', label: 'Previsión'),
  'foresight': (canon: 'foresight', label: 'Previsión'),
};

class AssessEngine {
  static double levelMult(int level) {
    final lvl = level.clamp(1, 10);
    return 1.0 + 0.1 * (lvl - 1);
  }

  static String normalizeKey(String text) {
    return text
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ñ', 'n')
        .replaceAll(RegExp(r'[^a-z]'), '');
  }

  static List<AssessStatDef> extractStats(Map<String, dynamic> raw) {
    final stats = raw['itemStats'];
    if (stats is! Map<String, dynamic>) return const [];
    final out = <AssessStatDef>[];
    final seen = <String>{};

    for (final entry in stats.entries) {
      final alias = _statAliases[normalizeKey(entry.key)];
      if (alias == null || seen.contains(alias.canon)) continue;
      final strVal = entry.value.toString();
      final parsed = double.tryParse(strVal.replaceAll('%', '').replaceAll(',', '.').trim()) ?? 0;
      if (parsed <= 0) continue;
      seen.add(alias.canon);
      out.add(AssessStatDef(
        key: entry.key,
        canon: alias.canon,
        label: alias.label,
        base: parsed,
        percent: strVal.contains('%'),
      ));
    }
    return out;
  }

  static AssessQualityResult? evaluate({
    required int level,
    required List<AssessStatInput> stats,
    required bool isEs,
  }) {
    final mult = levelMult(level);
    final ratios = <double>[];
    for (final s in stats) {
      final v = s.enteredValue;
      if (v == null || v <= 0 || s.baseValue <= 0) continue;
      ratios.add(v / (s.baseValue * mult));
    }
    if (ratios.isEmpty) return null;
    final avg = (ratios.reduce((a, b) => a + b) / ratios.length) * 100.0;

    final String label;
    final Color color;
    if (avg < 90) {
      label = isEs ? 'Pobre' : 'Poor';
      color = Colors.grey;
    } else if (avg < 100) {
      label = isEs ? 'Común' : 'Common';
      color = Colors.white70;
    } else if (avg < 120) {
      label = 'Superior';
      color = const Color(0xFF4CAF50);
    } else if (avg < 140) {
      label = isEs ? 'Famoso' : 'Famed';
      color = const Color(0xFF42A5F5);
    } else if (avg < 170) {
      label = isEs ? 'Legendario' : 'Legendary';
      color = const Color(0xFFAB47BC);
    } else {
      label = isEs ? 'Ornado' : 'Ornate';
      color = const Color(0xFFFF5252);
    }

    return AssessQualityResult(
      percent: avg,
      tierLabel: label,
      tierColor: color,
      outOfRange: avg < 70 || avg > 200,
    );
  }
}

class AssessScreen extends ConsumerStatefulWidget {
  const AssessScreen({super.key});

  @override
  ConsumerState<AssessScreen> createState() => _AssessScreenState();
}

class _AssessScreenState extends ConsumerState<AssessScreen> {
  static const _storageKey = 'assess_state_v1';
  final TextEditingController _searchCtrl = TextEditingController();
  List<AssessableItem> _catalog = const [];
  List<AssessableItem> _results = const [];
  final List<EvaluatedItemState> _evaluated = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAssessableItems();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAssessableItems() async {
    final db = ref.read(appDatabaseProvider);
    final items = await db.getEntriesByCategory('items');
    final list = <AssessableItem>[];

    for (final e in items) {
      try {
        final raw = jsonDecode(e.rawJson) as Map<String, dynamic>;
        final stats = AssessEngine.extractStats(raw);
        if (stats.isEmpty) continue;
        final displayName = e.nameEs?.isNotEmpty == true ? e.nameEs! : e.name;
        final searchStr = '${e.nameEs ?? ''} ${e.nameEn ?? ''} ${e.name}'.toLowerCase();
        list.add(AssessableItem(
          id: e.id,
          name: displayName,
          tier: e.tier,
          icon: e.icon,
          stats: stats,
          search: searchStr,
        ));
      } catch (_) {}
    }

    _catalog = list;
    _restoreState();
    if (mounted) setState(() => _loading = false);
  }

  void _onSearch(String q) {
    final clean = q.trim().toLowerCase();
    if (clean.length < 2) {
      setState(() => _results = const []);
      return;
    }
    final matches = _catalog.where((i) => i.search.contains(clean)).take(20).toList();
    setState(() => _results = matches);
  }

  void _selectItem(AssessableItem item) {
    final exists = _evaluated.any((e) => e.item.id == item.id);
    if (!exists) {
      _evaluated.insert(
        0,
        EvaluatedItemState(
          item: item,
          rows: [
            AssessRowState(
              level: 1,
              values: {for (final s in item.stats) s.key: null},
            ),
          ],
        ),
      );
    }
    _searchCtrl.clear();
    _results = const [];
    _saveState();
    setState(() {});
  }

  void _saveState() {
    final prefs = ref.read(sharedPreferencesProvider);
    if (_evaluated.isEmpty) {
      prefs.remove(_storageKey);
      return;
    }
    final payload = _evaluated
        .map((e) => {
              'itemId': e.item.id,
              'rows': e.rows.map((r) => r.toJson()).toList(),
            })
        .toList();
    prefs.setString(_storageKey, jsonEncode(payload));
  }

  void _restoreState() {
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      _evaluated.clear();
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) continue;
        final id = item['itemId']?.toString();
        final found = _catalog.where((c) => c.id == id).firstOrNull;
        if (found == null) continue;
        final rawRows = (item['rows'] as List<dynamic>? ?? const []);
        final rows = rawRows.whereType<Map<String, dynamic>>().map((r) {
          final lvl = (r['level'] is num) ? (r['level'] as num).toInt().clamp(1, 10) : 1;
          final vals = <String, double?>{};
          final rawVals = (r['values'] as Map<String, dynamic>? ?? const {});
          for (final s in found.stats) {
            final v = rawVals[s.key];
            vals[s.key] = v is num ? v.toDouble() : null;
          }
          return AssessRowState(level: lvl, values: vals);
        }).toList();
        _evaluated.add(EvaluatedItemState(
          item: found,
          rows: rows.isNotEmpty
              ? rows
              : [AssessRowState(level: 1, values: {for (final s in found.stats) s.key: null})],
        ));
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    final isEs = ref.watch(settingsProvider).isEs;

    return CodexBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: codex.toolbarBg,
          foregroundColor: codex.gold,
          title: Text(
            isEs ? 'EVALUAR CALIDAD (ASSESS)' : 'ASSESS ITEM QUALITY',
            style: const TextStyle(fontFamily: 'Cinzel', fontSize: 15, fontWeight: FontWeight.w700),
          ),
          actions: [
            if (_evaluated.isNotEmpty)
              IconButton(
                tooltip: isEs ? 'Limpiar todo' : 'Clear all',
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  _evaluated.clear();
                  _saveState();
                  setState(() {});
                },
              ),
          ],
        ),
        body: _loading
            ? Center(child: CircularProgressIndicator(color: codex.goldBright))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Search Codex items
                          TextField(
                            controller: _searchCtrl,
                            onChanged: _onSearch,
                            style: TextStyle(color: codex.textLight),
                            decoration: InputDecoration(
                              hintText: isEs
                                  ? 'Buscar objeto del Codex (arma, armadura, adorno...)'
                                  : 'Search Codex gear (weapon, armor, adornment...)',
                              hintStyle: TextStyle(color: codex.textMuted),
                              prefixIcon: Icon(Icons.search, color: codex.gold),
                              filled: true,
                              fillColor: codex.boxBg,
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
                          if (_results.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 6),
                              constraints: const BoxConstraints(maxHeight: 240),
                              decoration: BoxDecoration(
                                color: codex.boxBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: codex.gold),
                              ),
                              child: Material(
                                type: MaterialType.transparency,
                                child: ListView.builder(
                                shrinkWrap: true,
                                itemCount: _results.length,
                                itemBuilder: (_, i) {
                                  final r = _results[i];
                                  return ListTile(
                                    dense: true,
                                    leading: OrnaSprite(path: r.icon, size: 24),
                                    title: Text(r.name, style: TextStyle(color: codex.textLight)),
                                    trailing: Text('★${r.tier}', style: TextStyle(color: codex.goldBright)),
                                    onTap: () => _selectItem(r),
                                  );
                                },
                              ),
                              ),
                            ),
                          const SizedBox(height: 16),

                          if (_evaluated.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: codex.boxBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: codex.lineColor),
                              ),
                              child: Column(
                                children: [
                                  Icon(Icons.analytics_outlined, size: 40, color: codex.gold),
                                  const SizedBox(height: 10),
                                  Text(
                                    isEs
                                        ? 'Busca un objeto del Codex arriba y escribe sus estadísticas para calcular su calidad exacta.'
                                        : 'Search any Codex item above and enter its dropped stats to assess its quality.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: codex.textMuted),
                                  ),
                                ],
                              ),
                            )
                          else
                            ...List.generate(_evaluated.length, (itemIdx) {
                              final eval = _evaluated[itemIdx];
                              return _buildEvaluatedCard(eval, itemIdx, codex, isEs);
                            }),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildEvaluatedCard(
    EvaluatedItemState eval,
    int itemIdx,
    CodexThemeTokens codex,
    bool isEs,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: codex.boxBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: codex.lineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Item header
          Row(
            children: [
              OrnaSprite(path: eval.item.icon, size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${eval.item.name}  (★${eval.item.tier})',
                      style: TextStyle(
                        fontFamily: 'Cinzel',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: codex.goldBright,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: eval.item.stats.map((s) {
                        return Text(
                          '${s.label}: ${s.base.toStringAsFixed(0)}${s.percent ? '%' : ''}',
                          style: TextStyle(color: codex.textMuted, fontSize: 11.5),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.close, color: codex.textMuted),
                onPressed: () {
                  _evaluated.removeAt(itemIdx);
                  _saveState();
                  setState(() {});
                },
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Rows (copies of this item)
          ...List.generate(eval.rows.length, (rIdx) {
            final row = eval.rows[rIdx];
            final res = AssessEngine.evaluate(
              level: row.level,
              stats: eval.item.stats
                  .map((s) => AssessStatInput(
                        label: s.label,
                        baseValue: s.base,
                        enteredValue: row.values[s.key],
                      ))
                  .toList(),
              isEs: isEs,
            );

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: codex.pillBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: res?.tierColor.withValues(alpha: 0.55) ?? codex.lineColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 90,
                        child: DropdownButtonFormField<int>(
                          initialValue: row.level,
                          dropdownColor: codex.boxBg,
                          decoration: InputDecoration(
                            labelText: isEs ? 'Nivel' : 'Lv',
                            isDense: true,
                          ),
                          items: List.generate(
                            10,
                            (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                          ),
                          onChanged: (v) {
                            row.level = v ?? 1;
                            _saveState();
                            setState(() {});
                          },
                        ),
                      ),
                      ...eval.item.stats.map((s) {
                        return SizedBox(
                          width: 112,
                          child: TextFormField(
                            initialValue: row.values[s.key]?.toString() ?? '',
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            style: TextStyle(color: codex.textLight, fontSize: 13),
                            decoration: InputDecoration(
                              labelText: '${s.label}${s.percent ? ' (%)' : ''}',
                              hintText: s.base.toStringAsFixed(0),
                              isDense: true,
                            ),
                            onChanged: (v) {
                              row.values[s.key] = double.tryParse(v.replaceAll(',', '.').trim());
                              _saveState();
                              setState(() {});
                            },
                          ),
                        );
                      }),
                      if (eval.rows.length > 1)
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline, size: 18, color: Colors.redAccent),
                          onPressed: () {
                            eval.rows.removeAt(rIdx);
                            _saveState();
                            setState(() {});
                          },
                        ),
                    ],
                  ),
                  if (res != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '${res.percent.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontFamily: 'Cinzel',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: res.tierColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          res.tierLabel.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: res.tierColor,
                          ),
                        ),
                        if (res.outOfRange) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            isEs ? 'Revisa valores/nivel' : 'Check values/level',
                            style: const TextStyle(color: Colors.amber, fontSize: 11.5),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            );
          }),

          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                eval.rows.add(AssessRowState(
                  level: 1,
                  values: {for (final s in eval.item.stats) s.key: null},
                ));
                _saveState();
                setState(() {});
              },
              icon: const Icon(Icons.add, size: 16),
              label: Text(isEs ? 'Añadir otra copia' : 'Add another copy'),
            ),
          ),
        ],
      ),
    );
  }
}
