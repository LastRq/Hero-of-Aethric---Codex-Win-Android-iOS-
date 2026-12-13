import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/database/app_database.dart';
import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/theme/codex_theme.dart';
import '../../../shared/widgets/codex_shell.dart';
import '../../../shared/widgets/orna_sprite.dart';
import '../../codex/data/codex_provider.dart';
import '../../materials/data/materials_provider.dart';
import '../../materials/domain/material_models.dart';
import '../../materials/domain/material_utils.dart';
import 'forecast_image_exporter.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final codex = context.codex;
    final settings = ref.watch(settingsProvider);
    final matState = ref.watch(materialsProvider);
    final isEs = settings.isEs;

    return Column(
      children: [
        CodexTopHeader(
          onRefresh: () => ref.read(materialsProvider.notifier).refresh(),
        ),
        Expanded(
          child: RefreshIndicator(
            color: codex.goldBright,
            backgroundColor: codex.boxBg,
            onRefresh: () => ref.read(materialsProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (matState.isLoading && matState.today == null)
                          _buildSkeleton(codex)
                        else if (matState.today == null && matState.tomorrow == null)
                          _buildOfflineBox(context, ref, matState.errorMessage, isEs)
                        else ...[
                          if (matState.today != null)
                            _ForecastCard(
                              tag: isEs ? 'HOY' : 'TODAY',
                              subtitle: isEs ? 'Stock activo por gremio' : 'Active stock by guild',
                              forecast: matState.today!,
                              isToday: true,
                              gridMode: settings.materialsGridView,
                              isEs: isEs,
                              onToggleView: () =>
                                  ref.read(settingsProvider.notifier).toggleMaterialsViewMode(),
                              onExport: () => _openExportDialog(
                                context,
                                today: matState.today!,
                                tomorrow: matState.tomorrow,
                                isEs: isEs,
                              ),
                              onMaterialTap: (rawName) =>
                                  _openMaterialSheet(context, ref, rawName, isEs),
                            ),
                          const SizedBox(height: 18),
                          if (matState.tomorrow != null && matState.tomorrow!.guilds.isNotEmpty)
                            _ForecastCard(
                              tag: isEs ? 'MAÑANA' : 'TOMORROW',
                              subtitle: isEs ? 'Próximo stock por gremio' : 'Upcoming stock per guild',
                              forecast: matState.tomorrow!,
                              isToday: false,
                              gridMode: settings.materialsGridView,
                              isEs: isEs,
                              onToggleView: () =>
                                  ref.read(settingsProvider.notifier).toggleMaterialsViewMode(),
                              onMaterialTap: (rawName) =>
                                  _openMaterialSheet(context, ref, rawName, isEs),
                            ),
                          if (matState.lastUpdated != null) ...[
                            const SizedBox(height: 12),
                            Center(
                              child: Text(
                                '${isEs ? 'Última sincronización con Google Sheets:' : 'Last synced with Google Sheets:'} '
                                '${DateFormat('HH:mm:ss').format(matState.lastUpdated!)}',
                                style: TextStyle(color: codex.textMuted, fontSize: 11.5),
                              ),
                            ),
                          ],
                        ],
                        const CodexFooter(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSkeleton(CodexThemeTokens codex) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: codex.boxBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: codex.lineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(
          6,
          (i) => Container(
            height: 44,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: codex.pillBg.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOfflineBox(
    BuildContext context,
    WidgetRef ref,
    String? error,
    bool isEs,
  ) {
    final codex = context.codex;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: codex.boxBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: codex.lineColor),
      ),
      child: Column(
        children: [
          Icon(Icons.cloud_off_rounded, size: 42, color: codex.gold),
          const SizedBox(height: 10),
          Text(
            isEs ? 'Modo Offline Activado' : 'Offline Mode Active',
            style: TextStyle(
              fontFamily: 'Cinzel',
              fontSize: 16,
              color: codex.goldBright,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isEs
                ? 'El pronóstico diario requiere internet para consultar Google Sheets, pero el Códice completo, Calculadora, Torres y Eventos funcionan 100% offline.'
                : 'Daily guild forecast requires internet for live Google Sheets updates, while Codex, Calculator, Towers and Events work 100% offline.',
            textAlign: TextAlign.center,
            style: TextStyle(color: codex.textMuted, fontSize: 12.5),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: () => ref.read(materialsProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh),
                label: Text(isEs ? 'Reintentar' : 'Retry'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go('/codex'),
                icon: const Icon(Icons.menu_book_outlined),
                label: Text(isEs ? 'Abrir Códice Offline' : 'Open Offline Codex'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openExportDialog(
    BuildContext context, {
    required DayForecast today,
    DayForecast? tomorrow,
    required bool isEs,
  }) async {
    var mode = tomorrow != null && tomorrow.guilds.isNotEmpty
        ? ForecastExportMode.both
        : ForecastExportMode.single;
    var busy = false;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        final codex = dialogCtx.codex;
        return StatefulBuilder(
          builder: (ctx, setState) {
            Future<void> runExport({required bool share}) async {
              setState(() => busy = true);
              try {
                final png = await ForecastImageExporter.generatePngBytes(
                  today: today,
                  tomorrow: tomorrow,
                  mode: mode,
                  isEs: isEs,
                );
                final fileName =
                    'lastresources_forecast_${mode == ForecastExportMode.both ? 'today_tomorrow' : 'today'}.png';
                final path = await ForecastImageExporter.saveOrShare(
                  pngBytes: png,
                  share: share,
                  fileName: fileName,
                );
                if (ctx.mounted) {
                  Navigator.of(ctx).pop();
                  if (path != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          share
                              ? (isEs ? 'Imagen lista para compartir' : 'Image ready to share')
                              : (isEs ? 'PNG guardado en: $path' : 'PNG saved to: $path'),
                        ),
                      ),
                    );
                  }
                }
              } catch (e) {
                setState(() => busy = false);
                if (ctx.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            }

            return AlertDialog(
              title: Text(
                isEs ? 'Exportar Tabla de Stock (PNG)' : 'Export Stock Table (PNG)',
                style: TextStyle(fontFamily: 'Cinzel', color: codex.gold),
              ),
              content: RadioGroup<ForecastExportMode>(
                groupValue: mode,
                onChanged: (v) {
                  if (!busy && v != null) setState(() => mode = v);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RadioListTile<ForecastExportMode>(
                      value: ForecastExportMode.single,
                      activeColor: codex.goldBright,
                      title: Text(isEs ? 'Solo la tabla de Hoy' : "Today's Table Only"),
                    ),
                    if (tomorrow != null && tomorrow.guilds.isNotEmpty)
                      RadioListTile<ForecastExportMode>(
                        value: ForecastExportMode.both,
                        activeColor: codex.goldBright,
                        title: Text(isEs ? 'Ambas Tablas (Hoy izq. / Mañana der.)' : 'Both Tables (Side by Side)'),
                      ),
                    if (busy) ...[
                      const SizedBox(height: 12),
                      LinearProgressIndicator(color: codex.goldBright),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: busy ? null : () => Navigator.of(ctx).pop(),
                  child: Text(isEs ? 'Cancelar' : 'Cancel'),
                ),
                OutlinedButton.icon(
                  onPressed: busy ? null : () => runExport(share: false),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(isEs ? 'Descargar PNG' : 'Save PNG'),
                ),
                FilledButton.icon(
                  onPressed: busy ? null : () => runExport(share: true),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: Text(isEs ? 'Compartir' : 'Share'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openMaterialSheet(
    BuildContext context,
    WidgetRef ref,
    String rawName,
    bool isEs,
  ) async {
    final codex = context.codex;
    final clean = rawName.replaceAll(RegExp(r'\(.*?\)'), '').replaceAll(RegExp(r':.*$'), '').trim();
    final displayName = MaterialTranslator.instance.translate(clean, isEs: isEs);
    final nameEn = MaterialTranslator.instance.translate(clean, isEs: false);
    final result = ref.read(materialsProvider.notifier).searchMaterial(rawName);
    final reminders = ref.read(notificationsProvider);
    final hasReminder = reminders.hasMaterialReminder(rawName);

    // Fetch enriched Codex entry (description + droppedBy monsters/bosses)
    final db = ref.read(appDatabaseProvider);
    final CodexEntry? codexEntry =
        await db.findEntryByNameOrId(displayName) ?? await db.findEntryByNameOrId(nameEn);
    Map<String, dynamic> rawCodex = const {};
    if (codexEntry != null) {
      try {
        rawCodex = jsonDecode(codexEntry.rawJson) as Map<String, dynamic>;
      } catch (_) {}
    }
    final droppedBy = (rawCodex['droppedBy'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final desc = isEs
        ? (rawCodex['descriptionEs']?.toString() ?? codexEntry?.description ?? '')
        : (rawCodex['descriptionEn']?.toString() ?? codexEntry?.description ?? '');

    if (!context.mounted) return;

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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
                      child: OrnaSprite(
                        path: codexEntry?.icon.isNotEmpty == true
                            ? codexEntry!.icon
                            : getMaterialIcon(rawName),
                        size: 38,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: TextStyle(
                              fontFamily: 'Cinzel',
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: codex.goldBright,
                            ),
                          ),
                          Text(
                            '${codexEntry != null && codexEntry.tier > 0 ? '★ Tier ${codexEntry.tier} · ' : ''}'
                            '${codexEntry?.rarity != null ? '${codexEntry!.rarity} · ' : ''}'
                            '${isEs ? 'Material de Mejora' : 'Upgrade Material'}',
                            style: TextStyle(color: codex.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    if (hasReminder)
                      IconButton(
                        tooltip: isEs ? 'Quitar recordatorio' : 'Remove reminder',
                        icon: const Icon(Icons.alarm_off, color: Colors.redAccent),
                        onPressed: () async {
                          await ref.read(notificationsProvider.notifier).cancelMaterialReminder(rawName);
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                      ),
                  ],
                ),

                if (desc.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: codex.pillBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: codex.lineColor),
                    ),
                    child: Text(desc, style: TextStyle(color: codex.textLight, fontSize: 12.5)),
                  ),
                ],

                // Monsters & Bosses dropping this material
                const SizedBox(height: 14),
                Text(
                  isEs
                      ? 'MONSTRUOS Y JEFES QUE LO SUELTAN (${droppedBy.length})'
                      : 'DROPPED BY MONSTERS & BOSSES (${droppedBy.length})',
                  style: TextStyle(
                    fontFamily: 'Cinzel',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: codex.gold,
                  ),
                ),
                const SizedBox(height: 8),
                if (droppedBy.isEmpty)
                  Text(
                    isEs
                        ? 'Se obtiene habitualmente en tiendas de gremio, cofres o desmantelando equipo.'
                        : 'Commonly obtained in guild shops, dungeon chests, or dismantling gear.',
                    style: TextStyle(color: codex.textMuted, fontSize: 12),
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: droppedBy.take(16).map((src) {
                      final sName = (src['name'] ?? '').toString();
                      final sSprite = (src['sprite'] ?? '').toString();
                      final sTier = src['tier'];
                      return Chip(
                        backgroundColor: codex.pillBg,
                        side: BorderSide(color: codex.lineColor),
                        avatar: sSprite.isNotEmpty ? OrnaSprite(path: sSprite, size: 18) : null,
                        label: Text(
                          sTier != null ? '$sName (★$sTier)' : sName,
                          style: TextStyle(color: codex.textLight, fontSize: 11.5),
                        ),
                      );
                    }).toList(),
                  ),

                // Guild appearances & reminder scheduling
                const SizedBox(height: 16),
                Text(
                  isEs ? 'PRÓXIMAS APARICIONES Y RECORDATORIO' : 'NEXT GUILD APPEARANCES & REMINDER',
                  style: TextStyle(
                    fontFamily: 'Cinzel',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: codex.gold,
                  ),
                ),
                const SizedBox(height: 6),
                if (result == null || result.guildAppearances.isEmpty)
                  Text(
                    isEs ? 'Sin apariciones futuras registradas en el Excel.' : 'No upcoming appearances found.',
                    style: TextStyle(color: codex.textMuted, fontSize: 12),
                  )
                else
                  ...result.guildAppearances.map((app) {
                    final days = app.daysUntil;
                    final daysLabel = days == null
                        ? app.nextDate
                        : days == 0
                            ? (isEs ? 'Hoy' : 'Today')
                            : days == 1
                                ? (isEs ? 'Mañana' : 'Tomorrow')
                                : (isEs ? 'En $days días' : 'In $days days');
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: OrnaSprite(path: getGuildIcon(app.guildName), size: 22),
                      title: Text(app.guildName, style: TextStyle(color: codex.textLight, fontSize: 13)),
                      subtitle: Text(app.nextDate, style: TextStyle(color: codex.textMuted, fontSize: 11.5)),
                      trailing: FilledButton.tonalIcon(
                        onPressed: days == null || days <= 0
                            ? null
                            : () async {
                                await ref.read(notificationsProvider.notifier).scheduleMaterialReminder(
                                      rawName: rawName,
                                      displayName: displayName,
                                      guildName: app.guildName,
                                      daysUntil: days,
                                      isEs: isEs,
                                    );
                                if (ctx.mounted) {
                                  Navigator.of(ctx).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isEs
                                            ? 'Recordatorio programado para $displayName (${app.guildName})'
                                            : 'Reminder scheduled for $displayName (${app.guildName})',
                                      ),
                                    ),
                                  );
                                }
                              },
                        icon: const Icon(Icons.alarm_add_rounded, size: 15),
                        label: Text(daysLabel, style: const TextStyle(fontSize: 11.5)),
                      ),
                    );
                  }),

                // Action buttons: Calculate Proofs + View in Codex
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          final q = Uri.encodeComponent(nameEn);
                          context.push('/proofs?material=$q');
                        },
                        icon: const Icon(Icons.calculate_outlined, size: 17),
                        label: Text(isEs ? 'Calcular Pruebas' : 'Calculate Proofs'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          final q = Uri.encodeComponent(nameEn);
                          context.go('/codex?item=$q&cat=items');
                        },
                        icon: const Icon(Icons.menu_book_outlined, size: 17),
                        label: Text(isEs ? 'Ver en Códice' : 'View in Codex'),
                      ),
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
}

class _ForecastCard extends StatelessWidget {
  const _ForecastCard({
    required this.tag,
    required this.subtitle,
    required this.forecast,
    required this.isToday,
    required this.gridMode,
    required this.isEs,
    this.onToggleView,
    this.onExport,
    required this.onMaterialTap,
  });

  final String tag;
  final String subtitle;
  final DayForecast forecast;
  final bool isToday;
  final bool gridMode;
  final bool isEs;
  final VoidCallback? onToggleView;
  final VoidCallback? onExport;
  final ValueChanged<String> onMaterialTap;

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 680;

    return Container(
      decoration: BoxDecoration(
        color: codex.boxBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: codex.lineColor),
        boxShadow: [
          BoxShadow(
            color: codex.cardShadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: codex.gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: codex.gold.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isToday ? Icons.schedule : Icons.calendar_today,
                          size: 13,
                          color: codex.goldBright,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          tag,
                          style: TextStyle(
                            fontFamily: 'Cinzel',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: codex.goldBright,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      forecast.dateTitle.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Cinzel',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: codex.textLight,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              if (onToggleView != null || onExport != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onToggleView != null)
                      _SmallActionChip(
                        icon: gridMode ? Icons.view_list_rounded : Icons.grid_view_rounded,
                        label: gridMode
                            ? (isEs ? 'Lista' : 'List')
                            : (isEs ? 'Columnas' : 'Grid'),
                        onTap: onToggleView!,
                      ),
                    if (onExport != null) ...[
                      const SizedBox(width: 8),
                      _SmallActionChip(
                        icon: Icons.download_rounded,
                        label: isEs ? 'EXPORTAR' : 'EXPORT',
                        highlight: true,
                        onTap: onExport!,
                      ),
                    ],
                  ],
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: TextStyle(fontSize: 12, color: codex.textMuted)),
          const SizedBox(height: 10),
          if (gridMode)
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 560 ? 2 : 1;
                final itemW = (constraints.maxWidth - (cols - 1) * 10) / cols;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: forecast.guilds.map((g) {
                    return SizedBox(
                      width: itemW,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: codex.pillBg.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: codex.lineColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                OrnaSprite(path: getGuildIcon(g.guildName), size: 22),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    g.guildName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                      color: codex.textLight,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: g.materials
                                  .map((m) => _MaterialPill(
                                        rawName: m,
                                        isEs: isEs,
                                        onTap: () => onMaterialTap(m),
                                      ))
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            )
          else
            Column(
              children: forecast.guilds.map((g) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: codex.lineColor.withValues(alpha: 0.55))),
                  ),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 210,
                              child: Row(
                                children: [
                                  OrnaSprite(path: getGuildIcon(g.guildName), size: 24),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      g.guildName,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: codex.textLight,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: g.materials
                                    .map((m) => _MaterialPill(
                                          rawName: m,
                                          isEs: isEs,
                                          onTap: () => onMaterialTap(m),
                                        ))
                                    .toList(),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                OrnaSprite(path: getGuildIcon(g.guildName), size: 22),
                                const SizedBox(width: 8),
                                Text(
                                  g.guildName,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: codex.textLight,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: g.materials
                                  .map((m) => _MaterialPill(
                                        rawName: m,
                                        isEs: isEs,
                                        onTap: () => onMaterialTap(m),
                                      ))
                                  .toList(),
                            ),
                          ],
                        ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _SmallActionChip extends StatelessWidget {
  const _SmallActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: highlight ? codex.gold.withValues(alpha: 0.14) : codex.pillBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: highlight ? codex.gold : codex.lineColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: highlight ? codex.goldBright : codex.textMuted),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontFamily: highlight ? 'Cinzel' : 'MerriweatherSans',
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: highlight ? codex.goldBright : codex.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MaterialPill extends StatelessWidget {
  const _MaterialPill({
    required this.rawName,
    required this.isEs,
    required this.onTap,
  });

  final String rawName;
  final bool isEs;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    final label = MaterialTranslator.instance.translate(rawName, isEs: isEs);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        hoverColor: codex.pillHoverBg,
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 4, 9, 4),
          decoration: BoxDecoration(
            color: codex.pillBg,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: codex.lineColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: codex.isDark ? 0.25 : 0.06),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OrnaSprite(path: getMaterialIcon(rawName), size: 22),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.8,
                  fontWeight: FontWeight.w500,
                  color: codex.textLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
