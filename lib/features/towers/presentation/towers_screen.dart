import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/theme/codex_theme.dart';
import '../../../core/timer/timer_provider.dart';
import '../../../shared/widgets/codex_shell.dart';
import '../../../shared/widgets/orna_sprite.dart';
import '../domain/towers_service.dart';

enum _TowersTab { current, peaks, schedule }

class TowersScreen extends ConsumerStatefulWidget {
  const TowersScreen({super.key});

  @override
  ConsumerState<TowersScreen> createState() => _TowersScreenState();
}

class _TowersScreenState extends ConsumerState<TowersScreen> {
  _TowersTab _selectedTab = _TowersTab.current;
  TowerKind? _scheduleFilter;

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    final isEs = ref.watch(settingsProvider.select((s) => s.isEs));
    final notifState = ref.watch(notificationsProvider);

    final towers = TowersEngine.getTowers(isEs: isEs);
    final sortedPeaks = [...towers]..sort((a, b) {
        if (a.isMaxFloor && !b.isMaxFloor) return -1;
        if (!a.isMaxFloor && b.isMaxFloor) return 1;
        if (a.next50Date != null && b.next50Date != null) {
          return a.next50Date!.compareTo(b.next50Date!);
        }
        return 0;
      });
    final projections = TowersEngine.getUpcomingCheckpoints(count: 42);

    return Column(
      children: [
        CodexTopHeader(showQuickActions: false),
        Expanded(
          child: ListView(
            cacheExtent: 600,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Isolated 1-second countdown card so the rest of the list never rebuilds per second
                      _TowerGrowthHeroCard(isEs: isEs),
                      const SizedBox(height: 12),

                      // 3 Sub-Tabs matching towers.page.html
                      SegmentedButton<_TowersTab>(
                        segments: [
                          ButtonSegment(
                            value: _TowersTab.current,
                            icon: const Icon(Icons.flash_on_outlined, size: 16),
                            label: Text(isEs ? 'Pisos Actuales' : 'Current'),
                          ),
                          ButtonSegment(
                            value: _TowersTab.peaks,
                            icon: const Icon(Icons.auto_awesome, size: 16),
                            label: Text(isEs ? 'Próximos 50F' : 'Next 50F'),
                          ),
                          ButtonSegment(
                            value: _TowersTab.schedule,
                            icon: const Icon(Icons.calendar_month_outlined, size: 16),
                            label: Text(isEs ? 'Cronograma' : 'Schedule'),
                          ),
                        ],
                        selected: {_selectedTab},
                        onSelectionChanged: (s) => setState(() => _selectedTab = s.first),
                      ),
                      const SizedBox(height: 14),

                      if (_selectedTab == _TowersTab.current)
                        ...towers.map((t) => _buildTowerCard(context, t, notifState, codex, isEs))
                      else if (_selectedTab == _TowersTab.peaks) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: codex.gold.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: codex.gold.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            isEs
                                ? 'Planificador de 50 Pisos: próximas aperturas ordenadas cronológicamente.'
                                : 'Floor 50 Peak Planner: upcoming 50F openings sorted chronologically.',
                            style: TextStyle(color: codex.textLight, fontSize: 12.5),
                          ),
                        ),
                        ...sortedPeaks.map(
                          (t) => _buildTowerCard(context, t, notifState, codex, isEs),
                        ),
                      ] else ...[
                        // Tower Filter for 42-checkpoint Schedule
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            ChoiceChip(
                              label: Text(isEs ? 'Todas' : 'All'),
                              selected: _scheduleFilter == null,
                              onSelected: (_) => setState(() => _scheduleFilter = null),
                            ),
                            ...TowerKind.values.map((k) {
                              final meta = TowersEngine.metas[k]!;
                              return ChoiceChip(
                                label: Text(meta.name),
                                selected: _scheduleFilter == k,
                                onSelected: (_) => setState(() => _scheduleFilter = k),
                              );
                            }),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: codex.boxBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: codex.lineColor),
                          ),
                          child: Column(
                            children: projections.map((p) {
                              final visibleKinds = _scheduleFilter != null
                                  ? [_scheduleFilter!]
                                  : TowerKind.values;
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(color: codex.lineColor.withValues(alpha: 0.45)),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 110,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p.timeFormatted,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: codex.goldBright,
                                              fontSize: 13,
                                            ),
                                          ),
                                          Text(
                                            p.dateFormatted,
                                            style: TextStyle(color: codex.textMuted, fontSize: 11),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: visibleKinds.map((k) {
                                          final fl = p.floors[k]!;
                                          final meta = TowersEngine.metas[k]!;
                                          final is50 = fl == 50;
                                          return Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: is50
                                                  ? meta.color.withValues(alpha: 0.22)
                                                  : codex.pillBg,
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(
                                                color: is50 ? meta.color : codex.lineColor,
                                              ),
                                            ),
                                            child: Text(
                                              '${meta.name.substring(0, 3)} ${fl}F',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: is50 ? FontWeight.w700 : FontWeight.w500,
                                                color: is50 ? meta.color : codex.textLight,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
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

  Widget _buildTowerCard(
    BuildContext context,
    TowerInfo tower,
    NotificationsState notifState,
    CodexThemeTokens codex,
    bool isEs,
  ) {
    final hasAlert = notifState.hasTower50Reminder(tower.meta.kind);
    return InkWell(
      onTap: () => _openTowerDetailSheet(context, tower, isEs),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: codex.boxBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: tower.isMaxFloor ? tower.meta.color.withValues(alpha: 0.75) : codex.lineColor,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: tower.meta.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: tower.meta.color.withValues(alpha: 0.4)),
                  ),
                  child: OrnaSprite(
                    path: tower.meta.iconUrl,
                    size: 36,
                    fallbackIcon: Icons.castle_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tower.title,
                        style: TextStyle(
                          fontFamily: 'Cinzel',
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: codex.textLight,
                        ),
                      ),
                      Text(
                        '${tower.titanName} · ${tower.element}',
                        style: TextStyle(color: codex.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: tower.meta.color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: tower.meta.color),
                  ),
                  child: Text(
                    '${tower.currentFloor}F / 50F',
                    style: TextStyle(
                      fontFamily: 'Cinzel',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: tower.meta.color,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: isEs ? 'Avisar en Piso 50' : 'Notify at Floor 50',
                  icon: Icon(
                    hasAlert ? Icons.notifications_active : Icons.notifications_none,
                    color: hasAlert ? codex.goldBright : codex.textMuted,
                  ),
                  onPressed: tower.next50Date == null
                      ? null
                      : () async {
                          if (hasAlert) {
                            await ref
                                .read(notificationsProvider.notifier)
                                .cancelTower50Reminder(tower.meta.kind);
                          } else {
                            await ref.read(notificationsProvider.notifier).scheduleTower50Reminder(
                                  kind: tower.meta.kind,
                                  towerTitle: tower.title,
                                  targetDate: tower.next50Date!,
                                  isEs: isEs,
                                );
                          }
                        },
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: tower.progressPercent / 100,
                minHeight: 6,
                backgroundColor: codex.pillBg,
                color: tower.isMaxFloor ? const Color(0xFF10B981) : tower.meta.color,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(tower.next50Formatted, style: TextStyle(color: codex.textMuted, fontSize: 12)),
                Text(
                  '${tower.timeUntil50}  ·  ${isEs ? 'Ver aumentos ↗' : 'View resets ↗'}',
                  style: TextStyle(
                    color: tower.isMaxFloor ? const Color(0xFF34D399) : codex.goldBright,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openTowerDetailSheet(BuildContext context, TowerInfo tower, bool isEs) async {
    final codex = context.codex;
    final resets = TowersEngine.getUpcomingResetsForTower(tower.meta.kind, count: 8);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: codex.boxBg,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        side: BorderSide(color: tower.meta.color),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.62,
          maxChildSize: 0.88,
          builder: (_, scrollCtrl) {
            return ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    OrnaSprite(path: tower.meta.iconUrl, size: 46),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tower.title,
                            style: TextStyle(
                              fontFamily: 'Cinzel',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: tower.meta.color,
                            ),
                          ),
                          Text(
                            '${tower.titanName} · ${tower.element}',
                            style: TextStyle(color: codex.textMuted, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  isEs ? tower.meta.loreEs : tower.meta.loreEn,
                  style: TextStyle(color: codex.textLight, height: 1.4),
                ),
                const SizedBox(height: 16),
                Text(
                  isEs ? 'PRÓXIMOS 8 AUMENTOS DE PISO' : 'NEXT 8 FLOOR INCREASES',
                  style: TextStyle(
                    fontFamily: 'Cinzel',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: codex.gold,
                  ),
                ),
                const SizedBox(height: 8),
                ...resets.map((r) {
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      r.isFifty ? Icons.auto_awesome : Icons.trending_up,
                      color: r.isFifty ? tower.meta.color : codex.textMuted,
                    ),
                    title: Text(
                      '${r.dateFormatted} · ${r.timeFormatted}',
                      style: TextStyle(color: codex.textLight, fontSize: 13),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: r.isFifty ? tower.meta.color.withValues(alpha: 0.22) : codex.pillBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: r.isFifty ? tower.meta.color : codex.lineColor),
                      ),
                      child: Text(
                        '${r.floor}F',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: r.isFifty ? tower.meta.color : codex.textLight,
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    final q = Uri.encodeComponent(tower.meta.codexId);
                    context.go('/codex?item=$q&cat=bosses');
                  },
                  icon: const Icon(Icons.menu_book_outlined),
                  label: Text(isEs ? 'Ver Titán en el Códice' : 'View Titan in Codex'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _TowerGrowthHeroCard extends ConsumerWidget {
  const _TowerGrowthHeroCard({required this.isEs});

  final bool isEs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final codex = context.codex;
    ref.watch(timerProvider);
    final nextGrowth = TowersEngine.getNextGrowthCountdown();

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: codex.boxBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: codex.gold.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEs ? 'TOWER UP · PRÓXIMO CRECIMIENTO' : 'TOWER UP · NEXT GROWTH',
                  style: TextStyle(
                    fontFamily: 'Cinzel',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: codex.gold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isEs
                      ? 'Siguiente ciclo a las ${nextGrowth.targetFormatted} (~4-5h UTC)'
                      : 'Next cycle at ${nextGrowth.targetFormatted} (~4-5h UTC)',
                  style: TextStyle(color: codex.textMuted, fontSize: 12),
                ),
              ],
            ),
            Text(
              nextGrowth.formattedCountdown,
              style: TextStyle(
                fontFamily: 'Cinzel',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: codex.goldBright,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
