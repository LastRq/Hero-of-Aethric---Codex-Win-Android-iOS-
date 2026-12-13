import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/theme/codex_theme.dart';
import '../../../core/timer/timer_provider.dart';
import '../../../shared/widgets/codex_shell.dart';
import '../../codex/data/codex_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _currentVersion = '2.0.0';
  bool _checkingUpdate = false;
  String? _updateMessage;
  String? _downloadUrl;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted && info.version.isNotEmpty) {
        setState(() => _currentVersion = info.version);
      }
    }).catchError((_) {});
  }

  int _compareSemver(String a, String b) {
    final pa = a.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final pb = b.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final maxLen = pa.length > pb.length ? pa.length : pb.length;
    for (var i = 0; i < maxLen; i++) {
      final va = i < pa.length ? pa[i] : 0;
      final vb = i < pb.length ? pb[i] : 0;
      if (va != vb) return va.compareTo(vb);
    }
    return 0;
  }

  Future<void> _checkAppUpdates(bool isEs) async {
    if (_checkingUpdate) return;
    setState(() {
      _checkingUpdate = true;
      _updateMessage = null;
      _downloadUrl = null;
    });

    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 4),
      receiveTimeout: const Duration(seconds: 4),
    ));
    final ts = DateTime.now().millisecondsSinceEpoch;
    final urls = [
      'https://lastresources.vercel.app/assets/version.json?t=$ts',
      'https://raw.githubusercontent.com/Alexorim/LastCodex/main/src/assets/version.json?t=$ts',
      'https://cdn.jsdelivr.net/gh/Alexorim/LastCodex@main/src/assets/version.json?t=$ts',
    ];

    String? remoteVersion;
    String? remoteUrl;

    for (final url in urls) {
      try {
        final resp = await dio.get<dynamic>(url);
        final data = resp.data;
        if (data is Map<String, dynamic> && data['version'] != null) {
          remoteVersion = data['version'].toString();
          remoteUrl = data['downloadUrl']?.toString() ?? data['mirrorUrl']?.toString();
          break;
        }
      } catch (_) {}
    }
    dio.close();

    if (!mounted) return;
    if (remoteVersion == null) {
      setState(() {
        _checkingUpdate = false;
        _updateMessage = isEs
            ? 'No se pudo conectar para comprobar actualizaciones.'
            : 'Could not connect to check for updates.';
      });
      return;
    }

    final cmp = _compareSemver(remoteVersion, _currentVersion);
    setState(() {
      _checkingUpdate = false;
      if (cmp > 0) {
        _downloadUrl = remoteUrl;
        _updateMessage = isEs
            ? '¡Nueva versión disponible: v$remoteVersion!'
            : 'New version available: v$remoteVersion!';
      } else {
        _updateMessage = isEs
            ? 'Tienes la versión más reciente (v$_currentVersion).'
            : 'You are on the latest version (v$_currentVersion).';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    final settings = ref.watch(settingsProvider);
    final timer = ref.watch(timerProvider);
    final codexState = ref.watch(codexProvider);
    final notifState = ref.watch(notificationsProvider);
    final isEs = settings.isEs;
    final activeReminders = notifState.prioritizedUpcoming(maxOsPending: 48);

    return Column(
      children: [
        CodexTopHeader(showQuickActions: false),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Theme selector (4 exact themes)
                      _SettingsCard(
                        title: isEs ? 'TEMA VISUAL' : 'APPEARANCE THEME',
                        icon: Icons.palette_outlined,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _themePill(ref, AppThemeMode.codexDark, 'Codex Dark', settings.themeMode, codex),
                            _themePill(ref, AppThemeMode.amoled, 'AMOLED Black', settings.themeMode, codex),
                            _themePill(ref, AppThemeMode.light, isEs ? 'Pergamino Claro' : 'Light Parchment', settings.themeMode, codex),
                            _themePill(ref, AppThemeMode.sakura, 'Sakura', settings.themeMode, codex),
                          ],
                        ),
                      ),

                      // 2. Language selector (22 Orna languages)
                      _SettingsCard(
                        title: isEs ? 'IDIOMA (22 IDIOMAS ORNA)' : 'LANGUAGE (22 ORNA LANGUAGES)',
                        icon: Icons.language,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Text(settings.languageOption.flag, style: const TextStyle(fontSize: 24)),
                          title: Text(
                            settings.languageOption.name,
                            style: TextStyle(color: codex.textLight, fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${isEs ? 'Reinicio local' : 'Local reset'}: ${timer.localResetTime} · ${DateTime.now().timeZoneName}',
                            style: TextStyle(color: codex.textMuted, fontSize: 12),
                          ),
                          trailing: OutlinedButton(
                            onPressed: () => _openLanguageDialog(context, ref, isEs),
                            child: Text(isEs ? 'Cambiar' : 'Change'),
                          ),
                        ),
                      ),

                      // 3. Tower & Material Notifications
                      _SettingsCard(
                        title: isEs
                            ? 'ALERTAS Y RECORDATORIOS (${activeReminders.length} ACTIVOS)'
                            : 'ALERTS & REMINDERS (${activeReminders.length} ACTIVE)',
                        icon: Icons.notifications_active_outlined,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              activeThumbColor: codex.goldBright,
                              title: Text(
                                isEs ? 'Avisar todas las Torres en Piso 50' : 'Notify all Towers at Floor 50',
                                style: TextStyle(color: codex.textLight, fontSize: 14),
                              ),
                              value: notifState.allTowers50Enabled,
                              onChanged: (val) => ref
                                  .read(notificationsProvider.notifier)
                                  .setAllTowers50Enabled(val, isEs: isEs),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isEs ? 'Pisos personalizados (16–49):' : 'Custom floors (16–49):',
                              style: TextStyle(color: codex.textMuted, fontSize: 12),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                ...notifState.customFloors.map((f) => Chip(
                                      label: Text('${f}F'),
                                      onDeleted: () => ref
                                          .read(notificationsProvider.notifier)
                                          .removeCustomFloor(f, isEs: isEs),
                                    )),
                                ActionChip(
                                  avatar: const Icon(Icons.add, size: 16),
                                  label: Text(isEs ? 'Añadir piso' : 'Add floor'),
                                  onPressed: () => _openAddFloorDialog(context, ref, isEs),
                                ),
                              ],
                            ),
                            if (notifState.materialReminders.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                isEs ? 'Recordatorios de materiales:' : 'Material reminders:',
                                style: TextStyle(color: codex.textMuted, fontSize: 12),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: notifState.materialReminders.values.map((r) {
                                  return Chip(
                                    label: Text('${r.displayName ?? r.key} (${r.guild ?? ''})'),
                                    onDeleted: () => ref
                                        .read(notificationsProvider.notifier)
                                        .cancelMaterialReminder(r.key),
                                  );
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // 4. Codex SQLite FTS5 Sync
                      _SettingsCard(
                        title: isEs ? 'BASE DE DATOS DEL CODEX (SQLITE FTS5)' : 'CODEX DATABASE (SQLITE FTS5)',
                        icon: Icons.storage_rounded,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${codexState.totalCount} ${isEs ? 'entradas indexadas en FTS5' : 'entries indexed in FTS5'}',
                              style: TextStyle(color: codex.textLight, fontWeight: FontWeight.w600),
                            ),
                            if (codexState.syncProgress.statusText.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                codexState.syncProgress.statusText,
                                style: TextStyle(color: codex.textMuted, fontSize: 12),
                              ),
                            ],
                            if (codexState.syncProgress.running) ...[
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: codexState.syncProgress.percent / 100,
                                color: codex.goldBright,
                              ),
                            ],
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton.icon(
                                  onPressed: codexState.syncProgress.running
                                      ? null
                                      : () => ref.read(codexProvider.notifier).syncFromPlayOrna(),
                                  icon: const Icon(Icons.sync, size: 18),
                                  label: Text(isEs ? 'Sincronizar con PlayOrna' : 'Sync from PlayOrna'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: codexState.syncProgress.running
                                      ? null
                                      : () => ref.read(codexProvider.notifier).resetToDefault(),
                                  icon: const Icon(Icons.restore, size: 18),
                                  label: Text(isEs ? 'Restaurar local' : 'Reset local'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // 5. NEW: Versiones y Roadmap
                      _SettingsCard(
                        title: isEs ? 'VERSIONES Y ROADMAP' : 'VERSIONS & ROADMAP',
                        icon: Icons.rocket_launch_outlined,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'v$_currentVersion · ${isEs ? 'Nativa Flutter (Actual)' : 'Flutter Native (Current)'}',
                              style: TextStyle(
                                fontFamily: 'Cinzel',
                                fontWeight: FontWeight.w700,
                                color: codex.goldBright,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 6),
                            _bullet(isEs
                                ? 'Migración completa a Flutter nativo para Android, Windows e iOS.'
                                : 'Full native Flutter migration for Android, Windows, and iOS.', codex),
                            _bullet(isEs
                                ? 'Codex ultrarrápido con base de datos local, subcategorías oficiales, relaciones clicables y sincronización en vivo.'
                                : 'High-speed local Codex with official subcategories, clickable links, and live sync.', codex),
                            _bullet(isEs
                                ? 'Calculadora de Pruebas (14 monedas bidireccional) y Evaluador Assess conectado al Codex.'
                                : 'Proofs Calculator (14 currencies bidirectional) & Codex-backed Assess evaluator.', codex),
                            _bullet(isEs
                                ? 'Inicio con modal de drops, exportador PNG dual (Hoy/Mañana), Torres (3 vistas) y Calendario mensual de Eventos.'
                                : 'Home drops modal, dual-column PNG export, Towers (3 tabs) & monthly Events calendar.', codex),
                            const SizedBox(height: 12),
                            Text(
                              isEs ? 'PRÓXIMAS VERSIONES (ROADMAP)' : 'UPCOMING VERSIONS (ROADMAP)',
                              style: TextStyle(
                                fontFamily: 'Cinzel',
                                fontWeight: FontWeight.w700,
                                color: codex.gold,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            _bullet(isEs
                                ? 'v2.1 — Mapa interactivo de Aethric optimizado por tiles, marcadores y planos interiores de ciudades.'
                                : 'v2.1 — Tiled Aethric interactive map with markers and interior city maps.', codex),
                            _bullet(isEs
                                ? 'v2.2 — Árbol de Clases completo (7 familias, subclases y variantes celestiales).'
                                : 'v2.2 — Complete Class Progression Tree (7 families, subclasses & celestial variants).', codex),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: _checkingUpdate ? null : () => _checkAppUpdates(isEs),
                                  icon: _checkingUpdate
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        )
                                      : const Icon(Icons.cloud_download_outlined, size: 17),
                                  label: Text(isEs ? 'Buscar actualizaciones' : 'Check for updates'),
                                ),
                                if (_downloadUrl != null) ...[
                                  const SizedBox(width: 8),
                                  FilledButton.icon(
                                    onPressed: () {
                                      final uri = Uri.tryParse(_downloadUrl!);
                                      if (uri != null) {
                                        launchUrl(uri, mode: LaunchMode.externalApplication);
                                      }
                                    },
                                    icon: const Icon(Icons.download, size: 17),
                                    label: Text(isEs ? 'Descargar' : 'Download'),
                                  ),
                                ],
                              ],
                            ),
                            if (_updateMessage != null) ...[
                              const SizedBox(height: 8),
                              Text(_updateMessage!, style: TextStyle(color: codex.goldBright, fontSize: 12)),
                            ],
                          ],
                        ),
                      ),

                      // 6. Tools & Legal
                      _SettingsCard(
                        title: isEs ? 'HERRAMIENTAS Y LEGAL' : 'TOOLS & LEGAL',
                        icon: Icons.explore_outlined,
                        child: Column(
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.calculate_outlined, color: codex.gold),
                              title: Text(isEs ? 'Calculadora de Pruebas' : 'Proofs Calculator', style: TextStyle(color: codex.textLight)),
                              trailing: Icon(Icons.chevron_right, color: codex.gold),
                              onTap: () => context.push('/proofs'),
                            ),
                            Divider(height: 1, color: codex.lineColor),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.analytics_outlined, color: codex.gold),
                              title: Text(isEs ? 'Evaluador de Calidad (Assess)' : 'Item Quality Assess', style: TextStyle(color: codex.textLight)),
                              trailing: Icon(Icons.chevron_right, color: codex.gold),
                              onTap: () => context.push('/assess'),
                            ),
                            Divider(height: 1, color: codex.lineColor),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.map_outlined, color: codex.gold),
                              title: Text(isEs ? 'Mapa de Aethric (Beta)' : 'Aethric Map (Beta)', style: TextStyle(color: codex.textLight)),
                              trailing: Icon(Icons.chevron_right, color: codex.gold),
                              onTap: () => context.push('/map'),
                            ),
                            Divider(height: 1, color: codex.lineColor),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.gavel_outlined, color: codex.gold),
                              title: Text(isEs ? 'Aviso Legal y Créditos' : 'Legal & Credits', style: TextStyle(color: codex.textLight)),
                              trailing: Icon(Icons.chevron_right, color: codex.gold),
                              onTap: () => context.push('/legal'),
                            ),
                          ],
                        ),
                      ),
                      const CodexFooter(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bullet(String text, CodexThemeTokens codex) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('• ', style: TextStyle(color: codex.gold, fontWeight: FontWeight.w700)),
          Expanded(
            child: Text(text, style: TextStyle(color: codex.textMuted, fontSize: 12.5)),
          ),
        ],
      ),
    );
  }

  Widget _themePill(
    WidgetRef ref,
    AppThemeMode mode,
    String label,
    AppThemeMode current,
    CodexThemeTokens codex,
  ) {
    final selected = mode == current;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: codex.gold.withValues(alpha: 0.28),
      side: BorderSide(color: selected ? codex.gold : codex.lineColor),
      onSelected: (_) => ref.read(settingsProvider.notifier).setTheme(mode),
    );
  }

  Future<void> _openLanguageDialog(BuildContext context, WidgetRef ref, bool isEs) async {
    var filter = '';
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (_, setState) {
            final filtered = availableLanguages.where((l) {
              final q = filter.toLowerCase();
              return l.name.toLowerCase().contains(q) ||
                  l.subname.toLowerCase().contains(q) ||
                  l.code.toLowerCase().contains(q);
            }).toList();
            return AlertDialog(
              title: Text(isEs ? 'Seleccionar idioma' : 'Select Language'),
              content: SizedBox(
                width: 340,
                height: 380,
                child: Column(
                  children: [
                    TextField(
                      onChanged: (v) => setState(() => filter = v),
                      decoration: InputDecoration(
                        hintText: isEs ? 'Filtrar idioma...' : 'Filter language...',
                        prefixIcon: const Icon(Icons.search),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final opt = filtered[i];
                          return ListTile(
                            dense: true,
                            leading: Text(opt.flag, style: const TextStyle(fontSize: 20)),
                            title: Text(opt.name),
                            subtitle: Text(opt.code),
                            onTap: () {
                              ref.read(settingsProvider.notifier).setLanguage(opt.code);
                              Navigator.of(ctx).pop();
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openAddFloorDialog(BuildContext context, WidgetRef ref, bool isEs) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEs ? 'Añadir piso personalizado' : 'Add Custom Floor'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: isEs ? 'Ej. 25, 35, 40 (entre 16 y 49)' : 'E.g. 25, 35, 40 (16–49)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isEs ? 'Cancelar' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final floor = int.tryParse(ctrl.text.trim());
              if (floor != null && floor >= 16 && floor <= 49) {
                ref.read(notificationsProvider.notifier).addCustomFloor(floor, isEs: isEs);
                Navigator.of(ctx).pop();
              }
            },
            child: Text(isEs ? 'Guardar' : 'Save'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: codex.boxBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: codex.lineColor),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: codex.gold),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Cinzel',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: codex.gold,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
      ),
    );
  }
}
