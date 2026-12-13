import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Maps Orna guild names to their corresponding icon asset paths in `assets/guilds/`.
String getGuildIcon(String rawName) {
  if (rawName.isEmpty) return '';
  final lower = rawName.toLowerCase().trim();

  if (lower.contains('anguish')) return 'assets/guilds/proof_anguish.png';
  if (lower.contains('agony')) return 'assets/guilds/proof_agony.png';
  if (lower.contains('despair')) return 'assets/guilds/proof_despair.png';
  if (lower.contains('melancholy')) return 'assets/guilds/proof_melancholy.png';
  if (lower.contains('torment')) return 'assets/guilds/proof_torment.png';
  if (lower.contains('coral')) return 'assets/guilds/coral.png';
  if (lower.contains('deepshard') || lower.contains('shard') || lower.contains('dungeon')) {
    return 'assets/guilds/dungeon_shard.png';
  }
  if (lower.contains('monument')) return 'assets/guilds/proof_monument1.png';
  if (lower.contains('remembrance') || lower.contains('memory')) {
    return 'assets/guilds/proof_memory1.png';
  }
  if (lower.contains('sparring') || lower.contains('blade')) {
    return 'assets/guilds/proof_blades1.png';
  }
  if (lower.contains('trial')) return 'assets/guilds/proof_trials1.png';
  if (lower.contains('tower') || lower.contains('titan') || lower.contains('olympia')) {
    return 'assets/guilds/tower_fragment.png';
  }
  return '';
}

Color getGuildColor(String rawName) {
  if (rawName.isEmpty) return const Color(0xFF78909C);
  final lower = rawName.toLowerCase();
  if (lower.contains('anguish')) return const Color(0xFFFF5252);
  if (lower.contains('agony')) return const Color(0xFFFF7043);
  if (lower.contains('despair')) return const Color(0xFFAB47BC);
  if (lower.contains('melancholy')) return const Color(0xFF5C6BC0);
  if (lower.contains('torment')) return const Color(0xFF26A69A);
  if (lower.contains('coral')) return const Color(0xFFEC407A);
  if (lower.contains('deepshard') || lower.contains('shard')) return const Color(0xFF42A5F5);
  if (lower.contains('remembrance') || lower.contains('memory')) return const Color(0xFF26C6DA);
  if (lower.contains('sparring') || lower.contains('blade')) return const Color(0xFF66BB6A);
  if (lower.contains('trial')) return const Color(0xFFFFA726);
  if (lower.contains('tower') || lower.contains('titan')) return const Color(0xFF8D6E63);
  if (lower.contains('monument')) return const Color(0xFF7E57C2);
  return const Color(0xFF78909C);
}

const Map<String, String> _materialIconAliases = {
  'darkstone': 'dark_stone',
  'earthstone': 'earth_stone',
  'firestone': 'fire_stone',
  'lightningstone': 'lightning_stone',
  'waterstone': 'water_stone',
  'pure_dark_stone': 'pure_darkstone',
  'pure_light_stone': 'pure_lightstone',
  'pure_water_stone': 'pure_waterstone',
  'pure_drac': 'pure_draconite',
  'drac': 'draconite',
  'red_drac': 'red_draconite',
  'wolf_s_blood': 'wolf_blood',
  'wolfs_blood': 'wolf_blood',
  'wolfsblood': 'wolf_blood',
  'wolf_blood': 'wolf_blood',
  'eyestone': 'eye',
  'demonic_ore': 'demonstone',
  'deepshard': 'deepshards',
  'deepshards': 'deepshards',
  'broken_statues': 'broken_statue',
  'undead_bones': 'undead_bone',
  'bones': 'bone',
  'stones': 'stone',
  'woods': 'wood',
};

/// Maps Orna material names to local pixel-art asset paths.
String getMaterialIcon(String rawName) {
  if (rawName.isEmpty) return '';
  var name = rawName.toLowerCase().trim();
  name = name.replaceAll(RegExp(r'\(.*?\)'), '').replaceAll(RegExp(r':.*$'), '').trim();
  name = name.replaceAll(RegExp(r"['’" '"]'), '');
  var key = name
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  key = _materialIconAliases[key] ?? key;
  return 'assets/materials/$key.png';
}

class MaterialTranslation {
  const MaterialTranslation({
    required this.en,
    required this.es,
    this.aliases = const [],
  });

  final String en;
  final String es;
  final List<String> aliases;
}

class MaterialTranslator {
  MaterialTranslator._();
  static final MaterialTranslator instance = MaterialTranslator._();

  final Map<String, MaterialTranslation> _translations = {};
  final Map<String, String> _aliasToKey = {};
  bool _loaded = false;

  static String normalizeKey(String str) {
    if (str.isEmpty) return '';
    return str
        .toLowerCase()
        .replaceAll(RegExp(r'\(.*?\)'), '')
        .replaceAll(RegExp(r':.*$'), '')
        .replaceAll(RegExp(r"['’" '"]'), '')
        .replaceAll(RegExp(r'[^a-z0-9áéíóúñü]+', caseSensitive: false), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '')
        .trim();
  }

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    try {
      final raw = await rootBundle.loadString('assets/data/material-translate.json');
      loadFromJsonString(raw);
    } catch (_) {
      _loaded = true;
    }
  }

  void loadFromJsonString(String rawJson) {
    _translations.clear();
    _aliasToKey.clear();
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final transObj = decoded['translations'] as Map<String, dynamic>? ?? const {};
    for (final entry in transObj.entries) {
      final map = entry.value as Map<String, dynamic>;
      final item = MaterialTranslation(
        en: map['en'] as String? ?? '',
        es: map['es'] as String? ?? '',
        aliases: (map['aliases'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
      );
      final normKey = normalizeKey(entry.key);
      _translations[normKey] = item;
      if (item.en.isNotEmpty) _aliasToKey[normalizeKey(item.en)] = normKey;
      if (item.es.isNotEmpty) _aliasToKey[normalizeKey(item.es)] = normKey;
      for (final a in item.aliases) {
        _aliasToKey[normalizeKey(a)] = normKey;
      }
    }
    _loaded = true;
  }

  String translate(String rawName, {required bool isEs}) {
    if (rawName.isEmpty) return '';
    final cleanName = rawName
        .replaceAll(RegExp(r'\(.*?\)'), '')
        .replaceAll(RegExp(r':.*$'), '')
        .trim();
    final norm = normalizeKey(cleanName);
    final targetKey = _aliasToKey[norm] ?? norm;
    var entry = _translations[targetKey];

    if (entry == null) {
      final stripped = norm.replaceAll('_', '');
      for (final kv in _translations.entries) {
        if (kv.key.replaceAll('_', '') == stripped) {
          entry = kv.value;
          break;
        }
      }
    }

    if (entry != null) {
      if (isEs && entry.es.isNotEmpty) return entry.es;
      if (!isEs && entry.en.isNotEmpty) return entry.en;
    }
    return cleanName.isNotEmpty ? cleanName : rawName;
  }

  bool matchesQuery(String rawName, String query) {
    if (query.trim().isEmpty) return true;
    final q = query.trim().toLowerCase();
    if (rawName.toLowerCase().contains(q)) return true;

    final norm = normalizeKey(rawName);
    final targetKey = _aliasToKey[norm] ?? norm;
    final entry = _translations[targetKey];
    if (entry != null) {
      if (entry.en.toLowerCase().contains(q)) return true;
      if (entry.es.toLowerCase().contains(q)) return true;
      for (final a in entry.aliases) {
        if (a.toLowerCase().contains(q)) return true;
      }
    }
    return false;
  }
}
