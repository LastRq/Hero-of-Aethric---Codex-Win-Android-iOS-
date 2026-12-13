import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum TowerKind { selene, eos, oceanus, themis, prometheus }

class TowerMeta {
  const TowerMeta({
    required this.kind,
    required this.name,
    required this.titanNameEs,
    required this.titanNameEn,
    required this.codexId,
    required this.elementEs,
    required this.elementEn,
    required this.color,
    required this.iconUrl,
    required this.loreEs,
    required this.loreEn,
  });

  final TowerKind kind;
  final String name;
  final String titanNameEs;
  final String titanNameEn;
  final String codexId;
  final String elementEs;
  final String elementEn;
  final Color color;
  final String iconUrl;
  final String loreEs;
  final String loreEn;
}

class TowerInfo {
  const TowerInfo({
    required this.meta,
    required this.title,
    required this.titanName,
    required this.element,
    required this.currentFloor,
    required this.progressPercent,
    required this.isMaxFloor,
    required this.isNearMax,
    required this.next50Date,
    required this.next50Formatted,
    required this.timeUntil50,
  });

  final TowerMeta meta;
  final String title;
  final String titanName;
  final String element;
  final int currentFloor;
  final int progressPercent;
  final bool isMaxFloor;
  final bool isNearMax;
  final DateTime? next50Date;
  final String next50Formatted;
  final String timeUntil50;
}

class NextGrowthTimer {
  const NextGrowthTimer({
    required this.targetTime,
    required this.targetFormatted,
    required this.remainingSecondsTotal,
    required this.formattedCountdown,
  });

  final DateTime targetTime;
  final String targetFormatted;
  final int remainingSecondsTotal;
  final String formattedCountdown;
}

class CheckpointProjection {
  const CheckpointProjection({
    required this.time,
    required this.timeFormatted,
    required this.dateFormatted,
    required this.floors,
    required this.towersAt50,
  });

  final DateTime time;
  final String timeFormatted;
  final String dateFormatted;
  final Map<TowerKind, int> floors;
  final List<TowerKind> towersAt50;
}

class TowersEngine {
  static const List<TowerKind> kinds = TowerKind.values;
  static const List<int> _baseFloors = [35, 30, 25, 20, 15];
  static final DateTime _baseDate = DateTime.utc(2023, 12, 7, 0, 0, 0);
  static const int _minutes35Days = 35 * 24 * 60;

  static const List<(int, int)> checkpointsUtc = [
    (1, 0),
    (5, 0),
    (10, 0),
    (15, 0),
    (15, 36),
    (20, 0),
  ];

  static const Map<TowerKind, TowerMeta> metas = {
    TowerKind.selene: TowerMeta(
      kind: TowerKind.selene,
      name: 'Selene',
      titanNameEs: 'Titán Selene',
      titanNameEn: 'Titan Selene',
      codexId: '106ab57f-7c23-4a44-9933-419f95a56df3',
      elementEs: 'Luna / Arcano',
      elementEn: 'Moon / Arcana',
      color: Color(0xFFC084FC),
      iconUrl: 'https://playorna.com/static/img/bosses/titan_selene.png',
      loreEs: 'La Torre de la Diosa de la Luna. Otorga esquirlas celestiales para báculos mágicos y clases de invocador.',
      loreEn: 'Tower of the Moon Goddess. Grants celestial shards for magical staves and summoner classes.',
    ),
    TowerKind.eos: TowerMeta(
      kind: TowerKind.eos,
      name: 'Eos',
      titanNameEs: 'Titán Eos',
      titanNameEn: 'Titan Eos',
      codexId: '087307fa-4d6b-4a7c-a83b-dc681763debc',
      elementEs: 'Luz / Amanecer',
      elementEn: 'Dawn / Holy',
      color: Color(0xFFFBBF24),
      iconUrl: 'https://playorna.com/static/img/bosses/titan_eos.png',
      loreEs: 'La Torre del Amanecer. Famosa por sus esquirlas para instrumentos celestiales y artefactos sagrados.',
      loreEn: 'Tower of the Dawn. Renowned for celestial instruments and sacred support artifacts.',
    ),
    TowerKind.oceanus: TowerMeta(
      kind: TowerKind.oceanus,
      name: 'Oceanus',
      titanNameEs: 'Titán Océano',
      titanNameEn: 'Titan Oceanus',
      codexId: '145d32e5-1fda-4638-83ea-2a77cfdcb67c',
      elementEs: 'Agua / Abismo',
      elementEn: 'Water / Abyss',
      color: Color(0xFF38BDF8),
      iconUrl: 'https://playorna.com/static/img/bosses/titan_oceanus.png',
      loreEs: 'La Torre de las Profundidades Abisales. Brinda esquirlas celestiales para dagas, arcos y equipo de destreza.',
      loreEn: 'Tower of the Abyssal Depths. Provides celestial shards for daggers, bows, and dexterity armor.',
    ),
    TowerKind.themis: TowerMeta(
      kind: TowerKind.themis,
      name: 'Themis',
      titanNameEs: 'Titán Temis',
      titanNameEn: 'Titan Themis',
      codexId: '0bd5d3a7-0815-4901-b76c-6fa7ed187e0b',
      elementEs: 'Justicia / Protección',
      elementEn: 'Justice / Ward',
      color: Color(0xFFEAB308),
      iconUrl: 'https://playorna.com/static/img/bosses/titan_themis.png',
      loreEs: 'La Torre de la Justicia Divina. Otorga esquirlas celestiales ideales para escudos de barrera y armas defensivas.',
      loreEn: 'Tower of Divine Justice. Grants celestial shards favored for ward shields and defensive weapons.',
    ),
    TowerKind.prometheus: TowerMeta(
      kind: TowerKind.prometheus,
      name: 'Prometheus',
      titanNameEs: 'Titán Prometeo',
      titanNameEn: 'Titan Prometheus',
      codexId: '9b6dcda5-a183-4efd-8a4b-eeaeda86aabf',
      elementEs: 'Fuego / Guerra',
      elementEn: 'Fire / Combat',
      color: Color(0xFFF87171),
      iconUrl: 'https://playorna.com/static/img/bosses/titan_prometheus.png',
      loreEs: 'La Torre del Portador del Fuego. Sus esquirlas alimentan alabardas colosales, espadones y armaduras pesadas.',
      loreEn: 'Tower of the Firebringer. Its celestial shards empower massive polearms, greatswords, and heavy armor.',
    ),
  };

  /// Exact 1:1 port of `TowersService.calculateRawFloors` from `towers.service.ts`.
  static Map<TowerKind, int> calculateRawFloors(DateTime time) {
    final diffMs = time.toUtc().millisecondsSinceEpoch - _baseDate.millisecondsSinceEpoch;
    var minutes = (diffMs.abs() / (1000 * 60)) % _minutes35Days;
    if (diffMs < 0) {
      minutes = _minutes35Days - minutes;
    }

    final day = (minutes / (60 * 24)).floor();
    final hour = ((minutes - day * 60 * 24) / 60).floor();
    final minute = (minutes - day * 60 * 24 - hour * 60).floor();

    var point = 0;
    if (hour > 0) point++;
    if (hour > 4) point++;
    if (hour > 9) point++;
    if (hour > 14) point += 2;
    if (hour == 15 && minute <= 35) point--;
    if (hour > 19) point++;

    final result = <TowerKind, int>{};
    for (var i = 0; i < kinds.length; i++) {
      final kind = kinds[i];
      final towerFloor = ((((_baseFloors[i] - 15 + day * 6).abs()) + point) % 35) + 15;
      final floor = (towerFloor >= 48 || (towerFloor == 15 && !(day % 35 == 0 && hour == 0)))
          ? 50
          : towerFloor;
      result[kind] = floor;
    }
    return result;
  }

  static DateTime? findNext50FloorDate(TowerKind kind, {DateTime? startTime, int maxDays = 35}) {
    final start = (startTime ?? DateTime.now()).toUtc();
    for (var d = 0; d < maxDays; d++) {
      for (final (ch, cm) in checkpointsUtc) {
        final checkDate = DateTime.utc(start.year, start.month, start.day + d, ch, cm);
        if (!checkDate.isAfter(start)) continue;
        if (calculateRawFloors(checkDate)[kind] == 50) {
          return checkDate;
        }
      }
    }
    return null;
  }

  static List<DateTime> findNextFloorDates(
    TowerKind kind,
    int minFloor, {
    int count = 2,
    DateTime? startTime,
    int maxDays = 35,
  }) {
    final start = (startTime ?? DateTime.now()).toUtc();
    final results = <DateTime>[];
    var prevFloor = calculateRawFloors(start)[kind]!;

    for (var d = 0; d < maxDays && results.length < count; d++) {
      for (final (ch, cm) in checkpointsUtc) {
        final checkDate = DateTime.utc(start.year, start.month, start.day + d, ch, cm);
        if (!checkDate.isAfter(start)) continue;
        final floor = calculateRawFloors(checkDate)[kind]!;
        if (floor >= minFloor && prevFloor < minFloor) {
          results.add(checkDate);
          if (results.length >= count) break;
        }
        prevFloor = floor;
      }
    }
    return results;
  }

  static List<TowerInfo> getTowers({required bool isEs, DateTime? time}) {
    final now = time ?? DateTime.now();
    final rawFloors = calculateRawFloors(now);

    return kinds.map((kind) {
      final meta = metas[kind]!;
      final floor = rawFloors[kind]!;
      final progress = (((floor - 15) / 35) * 100).floor().clamp(0, 100);
      final isMax = floor >= 48;
      final isNear = floor >= 45;

      final next50 = isMax ? null : findNext50FloorDate(kind, startTime: now);
      String next50Formatted = '';
      String timeUntil50 = '';

      if (isMax) {
        next50Formatted = isEs ? '¡Actualmente en 50 Pisos!' : 'Currently at 50 Floors!';
        timeUntil50 = isEs ? '¡Activa ahora!' : 'Active Now!';
      } else if (next50 != null) {
        final local = next50.toLocal();
        next50Formatted = DateFormat('EEE, MMM d · HH:mm').format(local);
        final diffHours = next50.difference(now.toUtc()).inHours;
        final diffDays = diffHours ~/ 24;
        final remHours = diffHours % 24;
        if (diffDays > 0) {
          timeUntil50 = isEs ? 'En ${diffDays}d ${remHours}h' : 'In ${diffDays}d ${remHours}h';
        } else {
          timeUntil50 = isEs ? 'En ${diffHours}h' : 'In ${diffHours}h';
        }
      }

      return TowerInfo(
        meta: meta,
        title: isEs ? 'Torre de ${meta.name}' : 'Tower of ${meta.name}',
        titanName: isEs ? meta.titanNameEs : meta.titanNameEn,
        element: isEs ? meta.elementEs : meta.elementEn,
        currentFloor: floor,
        progressPercent: progress,
        isMaxFloor: isMax,
        isNearMax: isNear,
        next50Date: next50,
        next50Formatted: next50Formatted,
        timeUntil50: timeUntil50,
      );
    }).toList();
  }

  static NextGrowthTimer getNextGrowthCountdown({DateTime? time}) {
    final now = (time ?? DateTime.now()).toUtc();
    DateTime? best;

    for (final d in const [0, 1]) {
      for (final (ch, cm) in checkpointsUtc) {
        final candidate = DateTime.utc(now.year, now.month, now.day + d, ch, cm);
        if (candidate.isAfter(now)) {
          if (best == null || candidate.isBefore(best)) {
            best = candidate;
          }
        }
      }
    }

    final target = best ?? now.add(const Duration(hours: 4));
    final secs = target.difference(now).inSeconds.clamp(0, 86400);
    final h = secs ~/ 3600;
    final m = (secs % 3600) ~/ 60;
    final s = secs % 60;
    return NextGrowthTimer(
      targetTime: target,
      targetFormatted: DateFormat('HH:mm').format(target.toLocal()),
      remainingSecondsTotal: secs,
      formattedCountdown:
          '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}',
    );
  }

  static List<CheckpointProjection> getUpcomingCheckpoints({
    int count = 42,
    DateTime? time,
  }) {
    final now = (time ?? DateTime.now()).toUtc();
    final list = <CheckpointProjection>[];
    for (var d = 0; d < 10 && list.length < count; d++) {
      for (final (ch, cm) in checkpointsUtc) {
        final dt = DateTime.utc(now.year, now.month, now.day + d, ch, cm);
        if (!dt.isAfter(now)) continue;
        final floors = calculateRawFloors(dt);
        final at50 = floors.entries.where((e) => e.value == 50).map((e) => e.key).toList();
        final local = dt.toLocal();
        list.add(CheckpointProjection(
          time: dt,
          timeFormatted: DateFormat('HH:mm').format(local),
          dateFormatted: DateFormat('EEE d MMM').format(local),
          floors: floors,
          towersAt50: at50,
        ));
        if (list.length >= count) break;
      }
    }
    return list;
  }

  /// Returns the next [count] checkpoint progressions for a specific tower.
  static List<({DateTime time, String timeFormatted, String dateFormatted, int floor, bool isFifty})>
      getUpcomingResetsForTower(TowerKind kind, {int count = 8, DateTime? time}) {
    final now = (time ?? DateTime.now()).toUtc();
    final list =
        <({DateTime time, String timeFormatted, String dateFormatted, int floor, bool isFifty})>[];
    for (var d = 0; d < 5 && list.length < count; d++) {
      for (final (ch, cm) in checkpointsUtc) {
        final dt = DateTime.utc(now.year, now.month, now.day + d, ch, cm);
        if (!dt.isAfter(now)) continue;
        final floor = calculateRawFloors(dt)[kind]!;
        final local = dt.toLocal();
        list.add((
          time: dt,
          timeFormatted: DateFormat('HH:mm').format(local),
          dateFormatted: DateFormat('EEE d MMM').format(local),
          floor: floor,
          isFifty: floor == 50,
        ));
        if (list.length >= count) break;
      }
    }
    return list;
  }
}
