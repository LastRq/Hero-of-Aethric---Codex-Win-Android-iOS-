import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/theme/codex_theme.dart';
import '../../../shared/widgets/codex_shell.dart';

class _MapMarker {
  const _MapMarker({
    required this.name,
    required this.type,
    required this.x,
    required this.y,
    this.tier,
    this.level,
    this.description,
  });

  final String name;
  final String type;
  final double x; // normalized 0..1 or percentage 0..100
  final double y;
  final String? tier;
  final String? level;
  final String? description;
}

const Map<String, ({String labelEs, String labelEn, String emoji, Color color})> _markerTypes = {
  'city': (labelEs: 'Ciudades / Towns', labelEn: 'Cities / Towns', emoji: '🏰', color: Color(0xFFF0A500)),
  'teleport': (labelEs: 'Waypoints / Portales', labelEn: 'Waypoints', emoji: '🌀', color: Color(0xFF38BDF8)),
  'dungeon': (labelEs: 'Dungeons', labelEn: 'Dungeons', emoji: '💀', color: Color(0xFFEF4444)),
  'celestial_tower': (labelEs: 'Torres Celestiales', labelEn: 'Celestial Towers', emoji: '🗼', color: Color(0xFFC084FC)),
  'arena': (labelEs: 'Arenas de Combate', labelEn: 'Arenas', emoji: '⚔️', color: Color(0xFFF97316)),
  'monument': (labelEs: 'Monumentos', labelEn: 'Monuments', emoji: '🗿', color: Color(0xFF10B981)),
};

class AethricMapScreen extends ConsumerStatefulWidget {
  const AethricMapScreen({super.key});

  @override
  ConsumerState<AethricMapScreen> createState() => _AethricMapScreenState();
}

class _AethricMapScreenState extends ConsumerState<AethricMapScreen> {
  final TransformationController _transformCtrl = TransformationController();
  final Set<String> _enabledTypes = {'city'};
  List<_MapMarker> _markers = const [];
  _MapMarker? _selected;

  @override
  void initState() {
    super.initState();
    _loadMarkers();
  }

  @override
  void dispose() {
    _transformCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMarkers() async {
    try {
      final raw = await rootBundle.loadString('assets/map/markers.json');
      final decoded = jsonDecode(raw);
      final List<dynamic> list = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> && decoded['markers'] is List
              ? decoded['markers'] as List<dynamic>
              : const []);

      final parsed = <_MapMarker>[];
      for (final item in list) {
        if (item is! Map<String, dynamic>) continue;
        final rawX = (item['x'] is num) ? (item['x'] as num).toDouble() : 50.0;
        final rawY = (item['y'] is num) ? (item['y'] as num).toDouble() : 50.0;
        parsed.add(_MapMarker(
          name: (item['name'] ?? item['title'] ?? 'Lugar').toString(),
          type: (item['type'] ?? 'city').toString(),
          x: rawX > 1.0 ? rawX / 100.0 : rawX,
          y: rawY > 1.0 ? rawY / 100.0 : rawY,
          tier: item['tier']?.toString(),
          level: item['level']?.toString(),
          description: item['description']?.toString(),
        ));
      }
      if (mounted) setState(() => _markers = parsed);
    } catch (_) {
      // Graceful fallback
    }
  }

  void _zoomBy(double factor) {
    final current = _transformCtrl.value.clone();
    current.scaleByDouble(factor, factor, factor, 1.0);
    _transformCtrl.value = current;
  }

  void _resetZoom() {
    _transformCtrl.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    final isEs = ref.watch(settingsProvider).isEs;
    final visibleMarkers = _markers.where((m) => _enabledTypes.contains(m.type)).toList();

    return CodexBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: codex.toolbarBg,
          foregroundColor: codex.gold,
          title: Text(
            isEs ? 'MAPA DE AETHRIC (NATIVO)' : 'AETHRIC MAP (NATIVE)',
            style: const TextStyle(fontFamily: 'Cinzel', fontSize: 15, fontWeight: FontWeight.w700),
          ),
          actions: [
            IconButton(
              tooltip: isEs ? 'Filtros' : 'Filters',
              icon: const Icon(Icons.filter_alt_outlined),
              onPressed: () => _openFilterSheet(isEs),
            ),
          ],
        ),
        body: Stack(
          children: [
            InteractiveViewer(
              transformationController: _transformCtrl,
              minScale: 0.5,
              maxScale: 5.0,
              boundaryMargin: const EdgeInsets.all(200),
              child: Center(
                child: SizedBox(
                  width: 1400,
                  height: 1400,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Cap decoded texture width to 2048px to protect mobile GPU VRAM
                      Image.asset(
                        'assets/map/proyects/hero_of_aethric/map.png',
                        fit: BoxFit.contain,
                        cacheWidth: 2048,
                        filterQuality: FilterQuality.medium,
                      ),
                      ...visibleMarkers.map((m) {
                        final meta = _markerTypes[m.type];
                        return Positioned(
                          left: (m.x * 1400) - 14,
                          top: (m.y * 1400) - 14,
                          child: GestureDetector(
                            onTap: () => setState(() => _selected = m),
                            child: Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.78),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: meta?.color ?? codex.gold,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                meta?.emoji ?? '📍',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),

            // Floating Zoom HUD
            Positioned(
              right: 14,
              top: 14,
              child: Column(
                children: [
                  _hudBtn(Icons.add, () => _zoomBy(1.3), codex),
                  const SizedBox(height: 6),
                  _hudBtn(Icons.remove, () => _zoomBy(0.75), codex),
                  const SizedBox(height: 6),
                  _hudBtn(Icons.center_focus_strong, _resetZoom, codex),
                ],
              ),
            ),

            // Selected marker bottom card
            if (_selected != null)
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: codex.boxBg.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: codex.gold),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _markerTypes[_selected!.type]?.emoji ?? '📍',
                        style: const TextStyle(fontSize: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _selected!.name,
                              style: TextStyle(
                                fontFamily: 'Cinzel',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: codex.goldBright,
                              ),
                            ),
                            if (_selected!.description?.isNotEmpty == true)
                              Text(
                                _selected!.description!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: codex.textMuted, fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: codex.textMuted),
                        onPressed: () => setState(() => _selected = null),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _hudBtn(IconData icon, VoidCallback onTap, CodexThemeTokens codex) {
    return Material(
      color: codex.boxBg.withValues(alpha: 0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: codex.lineColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Icon(icon, size: 18, color: codex.goldBright),
        ),
      ),
    );
  }

  Future<void> _openFilterSheet(bool isEs) async {
    final codex = context.codex;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: codex.boxBg,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (_, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEs ? 'Filtros de Marcadores' : 'Marker Filters',
                        style: TextStyle(
                          fontFamily: 'Cinzel',
                          fontWeight: FontWeight.w700,
                          color: codex.gold,
                        ),
                      ),
                      Row(
                        children: [
                          TextButton(
                            onPressed: () {
                              setState(() => _enabledTypes.addAll(_markerTypes.keys));
                              setModalState(() {});
                            },
                            child: Text(isEs ? 'Todos' : 'All'),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() => _enabledTypes.clear());
                              setModalState(() {});
                            },
                            child: Text(isEs ? 'Ninguno' : 'None'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  ..._markerTypes.entries.map((entry) {
                    final checked = _enabledTypes.contains(entry.key);
                    return CheckboxListTile(
                      dense: true,
                      activeColor: codex.goldBright,
                      value: checked,
                      title: Text(
                        '${entry.value.emoji}  ${isEs ? entry.value.labelEs : entry.value.labelEn}',
                        style: TextStyle(color: codex.textLight),
                      ),
                      onChanged: (v) {
                        setState(() {
                          if (v == true) {
                            _enabledTypes.add(entry.key);
                          } else {
                            _enabledTypes.remove(entry.key);
                          }
                        });
                        setModalState(() {});
                      },
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
