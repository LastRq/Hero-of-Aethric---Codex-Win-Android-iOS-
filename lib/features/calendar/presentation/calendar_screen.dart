import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/theme/codex_theme.dart';
import '../../../shared/widgets/codex_shell.dart';
import '../../../shared/widgets/orna_sprite.dart';
import '../../materials/data/materials_provider.dart';
import '../../materials/domain/material_utils.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  String _query = '';
  String? _expandedMaterial;

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    final isEs = ref.watch(settingsProvider).isEs;
    final matState = ref.watch(materialsProvider);
    final notifState = ref.watch(notificationsProvider);

    final filtered = matState.catalog
        .where((item) => MaterialTranslator.instance.matchesQuery(item.materialName, _query))
        .toList();

    return Column(
      children: [
        CodexTopHeader(
          showQuickActions: false,
          onRefresh: () => ref.read(materialsProvider.notifier).refresh(),
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      style: TextStyle(color: codex.textLight),
                      decoration: InputDecoration(
                        hintText: isEs
                            ? 'Buscar material (ej. Nocturnita, Piedra Antigua...)'
                            : 'Search material (e.g. Darkstone, Stone...)',
                        hintStyle: TextStyle(color: codex.textMuted),
                        prefixIcon: Icon(Icons.search, color: codex.gold),
                        filled: true,
                        fillColor: codex.boxBg,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Text(
                              matState.isLoading
                                  ? (isEs ? 'Cargando catálogo...' : 'Loading catalog...')
                                  : (isEs ? 'Sin resultados para "$_query"' : 'No results for "$_query"'),
                              style: TextStyle(color: codex.textMuted),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(14, 4, 14, 92),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              final displayName = MaterialTranslator.instance.translate(
                                item.materialName,
                                isEs: isEs,
                              );
                              final isExpanded = _expandedMaterial == item.materialName;
                              final nearest = item.guildAppearances.isNotEmpty
                                  ? item.guildAppearances.first
                                  : null;
                              final hasAlarm = notifState.hasMaterialReminder(item.materialName);

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: codex.boxBg,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isExpanded ? codex.gold : codex.lineColor,
                                  ),
                                ),
                                child: Material(
                                  type: MaterialType.transparency,
                                  child: Column(
                                  children: [
                                    ListTile(
                                      onTap: () => setState(() {
                                        _expandedMaterial = isExpanded ? null : item.materialName;
                                      }),
                                      leading: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: codex.pillBg,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: codex.lineColor),
                                        ),
                                        child: OrnaSprite(
                                          path: getMaterialIcon(item.materialName),
                                          size: 26,
                                        ),
                                      ),
                                      title: Text(
                                        displayName,
                                        style: TextStyle(
                                          color: codex.textLight,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                      subtitle: nearest == null
                                          ? null
                                          : Text(
                                              '${nearest.guildName} · ${nearest.nextDate}',
                                              style: TextStyle(
                                                color: codex.textMuted,
                                                fontSize: 12,
                                              ),
                                            ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (nearest != null)
                                            IconButton(
                                              tooltip: isEs ? 'Recordatorio' : 'Reminder',
                                              icon: Icon(
                                                hasAlarm ? Icons.alarm_on : Icons.alarm_add_outlined,
                                                color: hasAlarm ? codex.goldBright : codex.textMuted,
                                              ),
                                              onPressed: () async {
                                                if (hasAlarm) {
                                                  await ref
                                                      .read(notificationsProvider.notifier)
                                                      .cancelMaterialReminder(item.materialName);
                                                } else if ((nearest.daysUntil ?? 0) > 0) {
                                                  await ref
                                                      .read(notificationsProvider.notifier)
                                                      .scheduleMaterialReminder(
                                                        rawName: item.materialName,
                                                        displayName: displayName,
                                                        guildName: nearest.guildName,
                                                        daysUntil: nearest.daysUntil!,
                                                        isEs: isEs,
                                                      );
                                                }
                                              },
                                            ),
                                          Icon(
                                            isExpanded
                                                ? Icons.keyboard_arrow_up
                                                : Icons.keyboard_arrow_down,
                                            color: codex.gold,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isExpanded)
                                      Container(
                                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                                        decoration: BoxDecoration(
                                          color: codex.pillBg.withValues(alpha: 0.45),
                                          borderRadius: const BorderRadius.vertical(
                                            bottom: Radius.circular(10),
                                          ),
                                        ),
                                        child: Column(
                                          children: item.guildAppearances.map((app) {
                                            final days = app.daysUntil;
                                            final badge = days == null
                                                ? app.nextDate
                                                : days == 0
                                                    ? (isEs ? 'HOY' : 'TODAY')
                                                    : days == 1
                                                        ? (isEs ? 'MAÑANA' : 'TOMORROW')
                                                        : (isEs ? 'En $days d' : 'In ${days}d');
                                            return Padding(
                                              padding: const EdgeInsets.only(top: 8),
                                              child: Row(
                                                children: [
                                                  OrnaSprite(
                                                    path: getGuildIcon(app.guildName),
                                                    size: 20,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      app.guildName,
                                                      style: TextStyle(
                                                        color: codex.textLight,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    app.nextDate,
                                                    style: TextStyle(
                                                      color: codex.textMuted,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: codex.gold.withValues(alpha: 0.16),
                                                      borderRadius: BorderRadius.circular(5),
                                                      border: Border.all(color: codex.lineColor),
                                                    ),
                                                    child: Text(
                                                      badge,
                                                      style: TextStyle(
                                                        color: codex.goldBright,
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                  ],
                                ),
                                ),
                              );
                            },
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
}
