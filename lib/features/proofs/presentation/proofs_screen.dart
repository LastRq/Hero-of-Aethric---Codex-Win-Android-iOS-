import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/theme/codex_theme.dart';
import '../../../shared/widgets/codex_shell.dart';
import '../../../shared/widgets/orna_sprite.dart';
import '../../codex/data/codex_provider.dart';

class ProofCurrency {
  const ProofCurrency({
    required this.id,
    required this.nameEs,
    required this.nameEn,
    required this.guildEs,
    required this.guildEn,
    required this.rate,
    required this.icon,
    required this.color,
    this.isLegacy = false,
  });

  final String id;
  final String nameEs;
  final String nameEn;
  final String guildEs;
  final String guildEn;
  final double rate;
  final String icon;
  final Color color;
  final bool isLegacy;
}

class ProofMaterialOption {
  const ProofMaterialOption({
    required this.id,
    required this.name,
    required this.nameEs,
    required this.nameEn,
    required this.tier,
    required this.rarity,
    required this.icon,
    required this.baseRate,
  });

  final String id;
  final String name;
  final String nameEs;
  final String nameEn;
  final int tier;
  final String rarity;
  final String icon;
  final int baseRate;
}

const double proofBaseDenominator = 100;

/// Exact 14 guild currencies matching `proofs.service.ts` 1:1.
const List<ProofCurrency> proofCurrencies = [
  ProofCurrency(
    id: 'proof-of-monument',
    nameEs: 'Prueba de Monumento',
    nameEn: 'Proof of Monument',
    guildEs: 'Gremio de Monumentos',
    guildEn: 'Monument Guild',
    rate: 10,
    icon: 'assets/codex/useables/proof_monument1.png',
    color: Color(0xFFE5A93C),
  ),
  ProofCurrency(
    id: 'proof-of-anguish',
    nameEs: 'Prueba de Angustia',
    nameEn: 'Proof of Anguish',
    guildEs: 'Círculo de la Angustia (1.0)',
    guildEn: 'Circle of Anguish (1.0)',
    rate: 1,
    icon: 'assets/codex/useables/proof_anguish.png',
    color: Color(0xFF9C27B0),
  ),
  ProofCurrency(
    id: 'proof-of-agony',
    nameEs: 'Prueba de Agonía',
    nameEn: 'Proof of Agony',
    guildEs: 'Círculo de la Angustia (2.0)',
    guildEn: 'Circle of Anguish (2.0)',
    rate: 1,
    icon: 'assets/codex/useables/proof_agony.png',
    color: Color(0xFFBA68C8),
  ),
  ProofCurrency(
    id: 'proof-of-despair',
    nameEs: 'Prueba de Desesperación',
    nameEn: 'Proof of Despair',
    guildEs: 'Círculo de la Angustia (2.0)',
    guildEn: 'Circle of Anguish (2.0)',
    rate: 1,
    icon: 'assets/codex/useables/proof_despair.png',
    color: Color(0xFF7E57C2),
  ),
  ProofCurrency(
    id: 'proof-of-melancholy',
    nameEs: 'Prueba de Melancolía',
    nameEn: 'Proof of Melancholy',
    guildEs: 'Círculo de la Angustia (2.0)',
    guildEn: 'Circle of Anguish (2.0)',
    rate: 1,
    icon: 'assets/codex/useables/proof_melancholy.png',
    color: Color(0xFF5C6BC0),
  ),
  ProofCurrency(
    id: 'proof-of-torment',
    nameEs: 'Prueba de Tormento',
    nameEn: 'Proof of Torment',
    guildEs: 'Círculo de la Angustia (2.0)',
    guildEn: 'Circle of Anguish (2.0)',
    rate: 1,
    icon: 'assets/codex/useables/proof_torment.png',
    color: Color(0xFFAB47BC),
  ),
  ProofCurrency(
    id: 'tower-shard',
    nameEs: 'Fragmento de Torre',
    nameEn: 'Tower Shard',
    guildEs: 'Torres Celestiales',
    guildEn: 'Celestial Towers',
    rate: 200,
    icon: 'assets/codex/useables/tower_fragment.png',
    color: Color(0xFF4FC3F7),
  ),
  ProofCurrency(
    id: 'coral',
    nameEs: 'Coral',
    nameEn: 'Coral',
    guildEs: 'Gremio del Coral',
    guildEn: 'Coral Guild',
    rate: 20,
    icon: 'assets/codex/items/coral.png',
    color: Color(0xFFFF7043),
  ),
  ProofCurrency(
    id: 'proof-of-sparring',
    nameEs: 'Prueba de Entrenamiento',
    nameEn: 'Proof of Sparring',
    guildEs: 'Hojas de Destreza (PvP)',
    guildEn: 'Blades of Finesse',
    rate: 4,
    icon: 'assets/codex/useables/proof_blades1.png',
    color: Color(0xFF4DB6AC),
  ),
  ProofCurrency(
    id: 'proof-of-felling',
    nameEs: 'Prueba de Derribo (Legacy)',
    nameEn: 'Proof of Felling (Legacy)',
    guildEs: 'Gremio de Tala (reemplazada por Agonía)',
    guildEn: 'Felling Guild (replaced by Agony)',
    rate: 20,
    icon: 'assets/codex/useables/proof_monument2.png',
    color: Color(0xFF8D6E63),
    isLegacy: true,
  ),
  ProofCurrency(
    id: 'deepshard',
    nameEs: 'Fragmento Profundo',
    nameEn: 'Deepshard',
    guildEs: 'Mazmorras Profundas',
    guildEn: 'Deep Dungeons',
    rate: 20,
    icon: 'assets/codex/items/dungeon_shard.png',
    color: Color(0xFF26A69A),
  ),
  ProofCurrency(
    id: 'proof-of-trials',
    nameEs: 'Prueba de Desafíos',
    nameEn: 'Proof of Trials',
    guildEs: 'Gremio de Desafíos',
    guildEn: 'Trials Guild',
    rate: 2,
    icon: 'assets/codex/useables/proof_trials1.png',
    color: Color(0xFFFFB74D),
  ),
  ProofCurrency(
    id: 'proof-of-effort',
    nameEs: 'Prueba de Esfuerzo',
    nameEn: 'Proof of Effort',
    guildEs: 'Gremio de Aventura',
    guildEn: 'Effort Guild',
    rate: 2,
    icon: 'assets/codex/useables/proof_adventure1.png',
    color: Color(0xFFFFA726),
  ),
  ProofCurrency(
    id: 'proof-of-remembrance',
    nameEs: 'Prueba de Memoria',
    nameEn: 'Proof of Remembrance',
    guildEs: 'Gremio de la Memoria',
    guildEn: 'Memory Guild',
    rate: 2,
    icon: 'assets/codex/useables/proof_memory1.png',
    color: Color(0xFFD4E157),
  ),
];

const Map<String, int> _rarityMultiplier = {
  'common': 0,
  'común': 0,
  'rare': 1,
  'raro': 1,
  'famed': 2,
  'afamado': 2,
  'legendary': 3,
  'legendario': 3,
};

class ProofsCalculator {
  /// Exact 1:1 port of `ProofsService.calculateBaseRate`.
  static int calculateBaseRate(int tier, String? rarity) {
    final t = tier <= 0 ? 1 : tier;
    final r = (rarity ?? 'common').toLowerCase().trim();
    final mult = _rarityMultiplier[r] ?? 0;
    return t * 10 + mult * 5;
  }

  /// Exact 1:1 port of `ProofsService.calculateProofCost` (`Math.ceil`).
  static int calculateCost({
    required int quantity,
    required int materialBaseRate,
    required ProofCurrency currency,
  }) {
    if (quantity <= 0 || materialBaseRate <= 0) return 0;
    return ((quantity * currency.rate * materialBaseRate) / proofBaseDenominator).ceil();
  }

  /// Exact 1:1 port of `ProofsService.calculateMaterialCountFromProof` (`Math.floor`).
  static int calculateMaterialsFromProofs({
    required int proofAmount,
    required int materialBaseRate,
    required ProofCurrency currency,
  }) {
    if (proofAmount <= 0 || materialBaseRate <= 0 || currency.rate <= 0) return 0;
    return ((proofAmount * proofBaseDenominator) / (currency.rate * materialBaseRate)).floor();
  }
}

class ProofsScreen extends ConsumerStatefulWidget {
  const ProofsScreen({super.key, this.initialMaterial});

  final String? initialMaterial;

  @override
  ConsumerState<ProofsScreen> createState() => _ProofsScreenState();
}

class _ProofsScreenState extends ConsumerState<ProofsScreen> {
  final TextEditingController _qtyCtrl = TextEditingController(text: '10');
  final TextEditingController _searchCtrl = TextEditingController();
  List<ProofMaterialOption> _allMaterials = const [];
  ProofMaterialOption? _selected;
  int _materialCount = 10;
  bool _pickingMaterial = false;
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadMaterials();
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMaterials() async {
    final db = ref.read(appDatabaseProvider);
    final rows = await db.getEntriesByCategory('items');
    final map = <String, ProofMaterialOption>{};

    for (final item in rows) {
      if (item.subcategory != 'material') continue;
      final rarity = (item.rarity ?? 'common').toLowerCase();
      final opt = ProofMaterialOption(
        id: item.id,
        name: item.name,
        nameEs: item.nameEs ?? item.name,
        nameEn: item.nameEn ?? item.name,
        tier: item.tier <= 0 ? 1 : item.tier,
        rarity: rarity,
        icon: item.icon.isNotEmpty ? item.icon : 'assets/codex/materials/steel.png',
        baseRate: ProofsCalculator.calculateBaseRate(item.tier, rarity),
      );
      final key = opt.nameEn.toLowerCase();
      map.putIfAbsent(key, () => opt);
    }

    final sorted = map.values.toList()
      ..sort((a, b) {
        if (b.tier != a.tier) return b.tier.compareTo(a.tier);
        return a.nameEn.compareTo(b.nameEn);
      });

    ProofMaterialOption? preselected;
    final query = widget.initialMaterial?.trim().toLowerCase();
    if (query != null && query.isNotEmpty) {
      final alias = (query == 'pure runestone' || query == 'runita pura')
          ? 'perfect runestone'
          : query;
      for (final m in sorted) {
        if (m.nameEn.toLowerCase() == query ||
            m.nameEn.toLowerCase() == alias ||
            m.nameEs.toLowerCase() == query ||
            m.nameEs.toLowerCase() == alias ||
            m.name.toLowerCase() == query) {
          preselected = m;
          break;
        }
      }
    }

    if (mounted) {
      setState(() {
        _allMaterials = sorted;
        _selected = preselected ?? (sorted.isNotEmpty ? sorted.first : null);
        _loading = false;
      });
    }
  }

  void _setMaterialCount(int count) {
    final safe = count < 0 ? 0 : count;
    _materialCount = safe;
    _qtyCtrl.text = '$safe';
    setState(() {});
  }

  Future<void> _openReverseDialog(ProofCurrency currency, bool isEs) async {
    if (_selected == null) return;
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isEs ? 'Tengo ${currency.nameEs}...' : 'I have ${currency.nameEn}...',
          style: TextStyle(fontFamily: 'Cinzel', fontSize: 15, color: currency.color),
        ),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            hintText: isEs ? 'Cantidad de pruebas disponibles' : 'Available proofs amount',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isEs ? 'Cancelar' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final amt = int.tryParse(ctrl.text.trim()) ?? 0;
              final computed = ProofsCalculator.calculateMaterialsFromProofs(
                proofAmount: amt,
                materialBaseRate: _selected!.baseRate,
                currency: currency,
              );
              _setMaterialCount(computed);
              Navigator.of(ctx).pop();
            },
            child: Text(isEs ? 'Calcular Materiales' : 'Calculate Materials'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    final isEs = ref.watch(settingsProvider).isEs;
    final numFmt = NumberFormat('#,##0');

    final filtered = _allMaterials.where((m) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim().toLowerCase();
      return m.name.toLowerCase().contains(q) ||
          m.nameEs.toLowerCase().contains(q) ||
          m.nameEn.toLowerCase().contains(q);
    }).toList();

    return CodexBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: codex.toolbarBg,
          foregroundColor: codex.gold,
          title: Text(
            isEs ? 'CALCULADORA DE PRUEBAS (14 MONEDAS)' : 'PROOFS CALCULATOR (14 CURRENCIES)',
            style: const TextStyle(fontFamily: 'Cinzel', fontSize: 14.5, fontWeight: FontWeight.w700),
          ),
          actions: [
            if (_selected != null)
              IconButton(
                tooltip: isEs ? 'Ver en Códice' : 'View in Codex',
                icon: const Icon(Icons.menu_book_outlined),
                onPressed: () {
                  final q = Uri.encodeComponent(_selected!.nameEn);
                  context.go('/codex?item=$q&cat=items');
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
                      constraints: const BoxConstraints(maxWidth: 860),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Selected Material Card + Selector
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: codex.boxBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: codex.gold.withValues(alpha: 0.45)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (_selected != null) ...[
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: codex.pillBg,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: codex.lineColor),
                                        ),
                                        child: OrnaSprite(path: _selected!.icon, size: 32),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isEs ? _selected!.nameEs : _selected!.nameEn,
                                              style: TextStyle(
                                                fontFamily: 'Cinzel',
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: codex.goldBright,
                                              ),
                                            ),
                                            Text(
                                              '★${_selected!.tier} · ${_selected!.rarity.toUpperCase()} · BaseRate ${_selected!.baseRate}',
                                              style: TextStyle(color: codex.textMuted, fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ] else
                                      Expanded(
                                        child: Text(
                                          isEs ? 'Selecciona un material del Codex' : 'Select a Codex material',
                                          style: TextStyle(color: codex.textMuted),
                                        ),
                                      ),
                                    FilledButton.tonalIcon(
                                      onPressed: () => setState(() => _pickingMaterial = !_pickingMaterial),
                                      icon: Icon(_pickingMaterial ? Icons.close : Icons.swap_horiz),
                                      label: Text(_pickingMaterial
                                          ? (isEs ? 'Cerrar' : 'Close')
                                          : (isEs ? 'Cambiar' : 'Change')),
                                    ),
                                  ],
                                ),
                                if (_pickingMaterial) ...[
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _searchCtrl,
                                    onChanged: (v) => setState(() => _searchQuery = v),
                                    style: TextStyle(color: codex.textLight),
                                    decoration: InputDecoration(
                                      hintText: isEs ? 'Buscar material...' : 'Search material...',
                                      prefixIcon: Icon(Icons.search, color: codex.gold),
                                      isDense: true,
                                      filled: true,
                                      fillColor: codex.pillBg,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(maxHeight: 220),
                                    child: Material(
                                      type: MaterialType.transparency,
                                      child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: filtered.length,
                                      itemBuilder: (_, i) {
                                        final mat = filtered[i];
                                        return ListTile(
                                          dense: true,
                                          leading: OrnaSprite(path: mat.icon, size: 22),
                                          title: Text(
                                            isEs ? mat.nameEs : mat.nameEn,
                                            style: TextStyle(color: codex.textLight, fontSize: 13),
                                          ),
                                          subtitle: Text(
                                            '★${mat.tier} · ${mat.rarity}',
                                            style: TextStyle(color: codex.textMuted, fontSize: 11),
                                          ),
                                          onTap: () => setState(() {
                                            _selected = mat;
                                            _pickingMaterial = false;
                                          }),
                                        );
                                      },
                                    ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _qtyCtrl,
                                        keyboardType: TextInputType.number,
                                        style: TextStyle(color: codex.textLight, fontSize: 16),
                                        onChanged: (v) => setState(
                                          () => _materialCount = (int.tryParse(v) ?? 0).clamp(0, 999999),
                                        ),
                                        decoration: InputDecoration(
                                          labelText: isEs ? 'Cantidad de material' : 'Material quantity',
                                          filled: true,
                                          fillColor: codex.pillBg,
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  children: [10, 50, 100, 250, 500, 1000].map((preset) {
                                    return ActionChip(
                                      label: Text('$preset'),
                                      onPressed: () => _setMaterialCount(preset),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  isEs
                                      ? 'Tip: Toca cualquier moneda abajo para hacer el cálculo inverso (Pruebas → Materiales).'
                                      : 'Tip: Tap any currency below for reverse calculation (Proofs → Materials).',
                                  style: TextStyle(color: codex.textMuted, fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // All 14 Currencies
                          ...proofCurrencies.map((currency) {
                            final cost = _selected == null
                                ? 0
                                : ProofsCalculator.calculateCost(
                                    quantity: _materialCount,
                                    materialBaseRate: _selected!.baseRate,
                                    currency: currency,
                                  );
                            return InkWell(
                              onTap: () => _openReverseDialog(currency, isEs),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: currency.color.withValues(alpha: currency.isLegacy ? 0.25 : 0.45),
                                  ),
                                  gradient: LinearGradient(
                                    colors: [
                                      currency.color.withValues(alpha: 0.14),
                                      codex.boxBg,
                                    ],
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    OrnaSprite(path: currency.icon, size: 28),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isEs ? currency.nameEs : currency.nameEn,
                                            style: TextStyle(
                                              color: codex.textLight,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            isEs ? currency.guildEs : currency.guildEn,
                                            style: TextStyle(color: codex.textMuted, fontSize: 11.5),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          numFmt.format(cost),
                                          style: TextStyle(
                                            fontFamily: 'Cinzel',
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                            color: currency.color,
                                          ),
                                        ),
                                        Text(
                                          isEs ? 'Invertir ⇄' : 'Reverse ⇄',
                                          style: TextStyle(color: codex.textMuted, fontSize: 10),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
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
}
