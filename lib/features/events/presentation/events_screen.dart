import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/theme/codex_theme.dart';
import '../../../shared/widgets/codex_shell.dart';
import '../../../shared/widgets/orna_sprite.dart';

class OrnaCalendarEvent {
  const OrnaCalendarEvent({
    required this.id,
    required this.name,
    required this.startDay,
    required this.endDay,
    required this.icon,
    required this.color,
    required this.tag,
    required this.descriptionEs,
    required this.descriptionEn,
    required this.rewardsEs,
    required this.rewardsEn,
  });

  final String id;
  final String name;
  final int startDay;
  final int endDay;
  final String icon;
  final Color color;
  final String tag;
  final String descriptionEs;
  final String descriptionEn;
  final String rewardsEs;
  final String rewardsEn;
}

class EventsCalendarCell {
  const EventsCalendarCell({
    required this.dayNumber,
    required this.isCurrentMonth,
    required this.isToday,
    required this.events,
  });

  final int dayNumber;
  final bool isCurrentMonth;
  final bool isToday;
  final List<OrnaCalendarEvent> events;
}

const List<OrnaCalendarEvent> officialOrnaEvents = [
  OrnaCalendarEvent(
    id: 'surrounded-memories',
    name: 'Surrounded by Memories',
    startDay: 1,
    endDay: 5,
    icon: 'https://playorna.com/static/img/icons/amity.png',
    color: Color(0xFF00BCD4),
    tag: 'Amities',
    descriptionEs: 'Aparición aumentada de recuerdos ancestrales y amities míticas en el mundo abierto.',
    descriptionEn: 'Increased spawn rate of memory hunts and mythic amities across the realm.',
    rewardsEs: 'Amities exclusivas, Fragmentos de memoria',
    rewardsEn: 'Exclusive amities, Memory shards',
  ),
  OrnaCalendarEvent(
    id: 'riftfall',
    name: 'Riftfall',
    startDay: 2,
    endDay: 30,
    icon: 'https://playorna.com/static/img/icons/riftfall3.png',
    color: Color(0xFFAB47BC),
    tag: 'Event Raid & Bosses',
    descriptionEs: 'Fisuras dimensionales abriéndose en todo el reino. Invade los consejos oscuros y derrota a los jueces.',
    descriptionEn: 'Dimensional rifts opening across the realm. Invade dark counsels and vanquish judges.',
    rewardsEs: 'Shade of Rhada, Shade of Achlys, Equipo de invocador élite',
    rewardsEn: 'Shade of Rhada, Shade of Achlys, Elite summoner gear',
  ),
  OrnaCalendarEvent(
    id: 'lucky-event',
    name: 'Lucky Event',
    startDay: 4,
    endDay: 8,
    icon: 'https://playorna.com/static/img/icons/rewards.png',
    color: Color(0xFFFFB300),
    tag: 'Bonus Boost',
    descriptionEs: 'Bonificación extraordinaria de suerte en botines de mazmorras y enemigos en campo.',
    descriptionEn: 'Extraordinary luck multiplier applied to dungeon loot and world foes.',
    rewardsEs: '+25% Tasa de aparición de objetos raros',
    rewardsEn: '+25% Rare item drop rate',
  ),
  OrnaCalendarEvent(
    id: 'spelunking',
    name: 'Spelunking Event',
    startDay: 11,
    endDay: 14,
    icon: 'https://playorna.com/static/img/bosses/dweller.png',
    color: Color(0xFF8D6E63),
    tag: 'Dungeons',
    descriptionEs: 'Expediciones profundas en cavernas con monstruos de las profundidades y cofres secretos.',
    descriptionEn: 'Deep cavern expeditions featuring underworld dwellers and treasure troves.',
    rewardsEs: 'Subterranean Dwellers, Minerales raros',
    rewardsEn: 'Subterranean Dwellers, Rare crafting minerals',
  ),
  OrnaCalendarEvent(
    id: 'plight-apollyon',
    name: 'The Plight of Apollyon',
    startDay: 25,
    endDay: 30,
    icon: 'https://playorna.com/static/img/icons/apollyon.png',
    color: Color(0xFFE53935),
    tag: 'Kingdom Raid',
    descriptionEs: 'El destructor celestial desafía a los reinos. Consigue las armaduras más resistentes de Orna.',
    descriptionEn: 'The celestial destroyer challenges kingdom forces. Attain high-ward armor sets.',
    rewardsEs: 'Apollyon Raid Gear, Ward Armor',
    rewardsEn: 'Apollyon Raid Gear, Ward Armor',
  ),
  OrnaCalendarEvent(
    id: 'lunar-festival',
    name: 'Lunar Festival',
    startDay: 25,
    endDay: 30,
    icon: 'https://playorna.com/static/img/icons/moon.png',
    color: Color(0xFF5C6BC0),
    tag: 'Moon Festival',
    descriptionEs: 'Celebración bajo las estrellas. Criaturas nocturnas y seguidores lunares exclusivos.',
    descriptionEn: 'Starlight celebration under moonlight. Nightstalkers and lunar followers available.',
    rewardsEs: 'Lunar Pets, Hechizos celestiales',
    rewardsEn: 'Lunar Pets, Celestial Spells',
  ),
  OrnaCalendarEvent(
    id: 'exp-event',
    name: 'EXP Event',
    startDay: 25,
    endDay: 28,
    icon: 'https://playorna.com/static/img/icons/exp.png',
    color: Color(0xFF43A047),
    tag: 'Double XP',
    descriptionEs: 'Duplica toda la experiencia ganada derrotando monstruos, jefes y jefes de asalto.',
    descriptionEn: 'Double all experience earned by slaying monsters, bosses, and raid beasts.',
    rewardsEs: '+100% EXP global',
    rewardsEn: '+100% Global EXP',
  ),
];

/// Builds a 7-column Sun..Sat monthly calendar grid matching `events.page.ts`.
List<List<EventsCalendarCell>> buildEventsCalendarGrid(DateTime now) {
  final year = now.year;
  final month = now.month;
  final today = now.day;

  // DateTime.weekday: Mon=1..Sun=7 → convert to Sun=0..Sat=6
  final firstDaySunIndex = DateTime(year, month, 1).weekday % 7;
  final totalDays = DateTime(year, month + 1, 0).day;
  final prevMonthDays = DateTime(year, month, 0).day;

  final cells = <EventsCalendarCell>[];

  for (var i = firstDaySunIndex - 1; i >= 0; i--) {
    cells.add(EventsCalendarCell(
      dayNumber: prevMonthDays - i,
      isCurrentMonth: false,
      isToday: false,
      events: const [],
    ));
  }

  for (var day = 1; day <= totalDays; day++) {
    final active = officialOrnaEvents
        .where((ev) => day >= ev.startDay && day <= ev.endDay)
        .toList();
    cells.add(EventsCalendarCell(
      dayNumber: day,
      isCurrentMonth: true,
      isToday: day == today,
      events: active,
    ));
  }

  var nextDay = 1;
  while (cells.length % 7 != 0) {
    cells.add(EventsCalendarCell(
      dayNumber: nextDay++,
      isCurrentMonth: false,
      isToday: false,
      events: const [],
    ));
  }

  final weeks = <List<EventsCalendarCell>>[];
  for (var i = 0; i < cells.length; i += 7) {
    weeks.add(cells.sublist(i, i + 7));
  }
  return weeks;
}

class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  int? _selectedDay;
  OrnaCalendarEvent? _selectedEvent;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now().day;
    _selectedEvent = officialOrnaEvents
        .where((e) => today >= e.startDay && today <= e.endDay)
        .firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    final isEs = ref.watch(settingsProvider).isEs;
    final now = DateTime.now();
    final monthLabel = DateFormat('MMMM yyyy').format(now).toUpperCase();
    final weeks = buildEventsCalendarGrid(now);
    final weekDays = isEs
        ? const ['Dom', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb']
        : const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    final visibleEvents = _selectedDay == null
        ? officialOrnaEvents
        : officialOrnaEvents
            .where((e) => _selectedDay! >= e.startDay && _selectedDay! <= e.endDay)
            .toList();

    return CodexBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: codex.toolbarBg,
          foregroundColor: codex.gold,
          title: Text(
            isEs ? 'EVENTOS ORNA · $monthLabel' : 'ORNA EVENTS · $monthLabel',
            style: const TextStyle(fontFamily: 'Cinzel', fontSize: 15, fontWeight: FontWeight.w700),
          ),
          actions: [
            if (_selectedDay != null)
              TextButton(
                onPressed: () => setState(() => _selectedDay = null),
                child: Text(isEs ? 'Ver todo el mes' : 'Show full month'),
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 7-Column Interactive Monthly Calendar
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: codex.boxBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: codex.lineColor),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: weekDays.map((d) {
                              return Expanded(
                                child: Center(
                                  child: Text(
                                    d,
                                    style: TextStyle(
                                      fontFamily: 'Cinzel',
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: codex.gold,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 8),
                          ...weeks.map((week) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: week.map((cell) {
                                  final isSel = cell.isCurrentMonth && _selectedDay == cell.dayNumber;
                                  return Expanded(
                                    child: InkWell(
                                      onTap: !cell.isCurrentMonth
                                          ? null
                                          : () => setState(() {
                                                _selectedDay = isSel ? null : cell.dayNumber;
                                                if (cell.events.isNotEmpty) {
                                                  _selectedEvent = cell.events.first;
                                                }
                                              }),
                                      borderRadius: BorderRadius.circular(6),
                                      child: Container(
                                        height: 52,
                                        margin: const EdgeInsets.symmetric(horizontal: 2),
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: isSel
                                              ? codex.gold.withValues(alpha: 0.24)
                                              : (cell.isToday
                                                  ? codex.gold.withValues(alpha: 0.12)
                                                  : codex.pillBg.withValues(
                                                      alpha: cell.isCurrentMonth ? 0.65 : 0.2)),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(
                                            color: isSel || cell.isToday
                                                ? codex.goldBright
                                                : codex.lineColor.withValues(alpha: 0.45),
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '${cell.dayNumber}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: cell.isToday || isSel
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                                color: cell.isCurrentMonth
                                                    ? (cell.isToday ? codex.goldBright : codex.textLight)
                                                    : codex.textMuted.withValues(alpha: 0.4),
                                              ),
                                            ),
                                            if (cell.events.isNotEmpty)
                                              Wrap(
                                                spacing: 2,
                                                runSpacing: 2,
                                                alignment: WrapAlignment.center,
                                                children: cell.events.take(4).map((ev) {
                                                  return Container(
                                                    width: 7,
                                                    height: 7,
                                                    decoration: BoxDecoration(
                                                      color: ev.color,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_selectedDay != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          isEs
                              ? 'EVENTOS ACTIVOS EL DÍA $_selectedDay (${visibleEvents.length})'
                              : 'EVENTS ACTIVE ON DAY $_selectedDay (${visibleEvents.length})',
                          style: TextStyle(
                            fontFamily: 'Cinzel',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: codex.gold,
                          ),
                        ),
                      ),

                    ...visibleEvents.map((ev) {
                      final activeNow = now.day >= ev.startDay && now.day <= ev.endDay;
                      final highlighted = _selectedEvent?.id == ev.id;
                      return InkWell(
                        onTap: () => setState(() => _selectedEvent = ev),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: codex.boxBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: highlighted || activeNow ? ev.color : codex.lineColor,
                              width: highlighted || activeNow ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: ev.color.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: ev.color.withValues(alpha: 0.45)),
                                ),
                                child: OrnaSprite(path: ev.icon, size: 34),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          ev.name,
                                          style: TextStyle(
                                            fontFamily: 'Cinzel',
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: codex.textLight,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: ev.color.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          child: Text(
                                            '${isEs ? 'Días' : 'Days'} ${ev.startDay}–${ev.endDay}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: ev.color,
                                            ),
                                          ),
                                        ),
                                        if (activeNow)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.green.withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(5),
                                            ),
                                            child: Text(
                                              isEs ? 'ACTIVO' : 'LIVE',
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.greenAccent,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      isEs ? ev.descriptionEs : ev.descriptionEn,
                                      style: TextStyle(color: codex.textMuted, fontSize: 12.5),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${isEs ? 'Recompensas' : 'Rewards'}: ${isEs ? ev.rewardsEs : ev.rewardsEn}',
                                      style: TextStyle(
                                        color: codex.goldBright,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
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
