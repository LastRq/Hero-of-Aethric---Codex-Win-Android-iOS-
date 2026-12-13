import 'package:flutter_test/flutter_test.dart';
import 'package:last_resources/core/notifications/notification_scheduler.dart';
import 'package:last_resources/core/timer/timer_provider.dart';
import 'package:last_resources/features/assess/presentation/assess_screen.dart';
import 'package:last_resources/features/codex/data/codex_provider.dart';
import 'package:last_resources/features/events/presentation/events_screen.dart';
import 'package:last_resources/features/materials/data/forecast_csv_parser.dart';
import 'package:last_resources/features/proofs/presentation/proofs_screen.dart';
import 'package:last_resources/features/towers/domain/towers_service.dart';

void main() {
  group('TimerEngine (05:00 UTC daily shop reset)', () {
    test('detects 10-minute stale window after 05:00 UTC', () {
      expect(TimerEngine.isInStaleWindow(DateTime.utc(2026, 12, 13, 5, 0)), isTrue);
      expect(TimerEngine.isInStaleWindow(DateTime.utc(2026, 12, 13, 5, 9)), isTrue);
      expect(TimerEngine.isInStaleWindow(DateTime.utc(2026, 12, 13, 5, 10)), isFalse);
      expect(TimerEngine.isInStaleWindow(DateTime.utc(2026, 12, 13, 4, 59)), isFalse);
    });

    test('computes next reset correctly before and after 05:00 UTC', () {
      expect(
        TimerEngine.nextResetUtc(DateTime.utc(2026, 12, 13, 4, 0)),
        DateTime.utc(2026, 12, 13, 5, 0),
      );
      expect(
        TimerEngine.nextResetUtc(DateTime.utc(2026, 12, 13, 5, 0)),
        DateTime.utc(2026, 12, 14, 5, 0),
      );
    });
  });

  group('TowersEngine (35-day deterministic cycle)', () {
    test('returns valid floors between 15 and 50 for all 5 titans', () {
      final floors = TowersEngine.calculateRawFloors(DateTime.utc(2026, 12, 13, 12, 0));
      expect(floors.length, 5);
      for (final f in floors.values) {
        expect(f, inInclusiveRange(15, 50));
      }
    });

    test('finds upcoming 50F date, 42 checkpoints, and 8 per-tower resets', () {
      final start = DateTime.utc(2026, 12, 13, 12, 0);
      for (final kind in TowerKind.values) {
        final next50 = TowersEngine.findNext50FloorDate(kind, startTime: start);
        expect(next50, isNotNull);
        expect(TowersEngine.calculateRawFloors(next50!)[kind], 50);
      }
      expect(TowersEngine.getUpcomingCheckpoints(count: 42, time: start).length, 42);
      expect(TowersEngine.getUpcomingResetsForTower(TowerKind.selene, count: 8, time: start).length, 8);
    });
  });

  group('Codex PlayOrna Sync & Enriched Merge', () {
    test('reads PlayOrna `pages` key and preserves enriched local stats/drops', () {
      const html = '<script id="codex-bootstrap" type="application/json">{"pages":14,"results":[]}</script>';
      final parsed = extractCodexBootstrapJson(html);
      expect(extractBootstrapPageCount(parsed), 14);

      final merged = mergePlayOrnaEntries(
        esEntries: {
          '/codex/items/darkstone/': {
            'id': 'mat-1',
            'name': 'Nocturnita',
            'category': 'items',
            'tier': 5,
            'sprite': '/static/img/materials/dark_stone.png',
            'url': '/codex/items/darkstone/',
          },
        },
        enEntries: {
          '/codex/items/darkstone/': {
            'id': 'mat-1',
            'name': 'Darkstone',
            'category': 'items',
            'tier': 5,
            'url': '/codex/items/darkstone/',
          },
        },
        existingByKey: {
          'mat-1': {
            'id': 'mat-1',
            'itemStats': {'Ataque': '45'},
            'droppedBy': [
              {'name': 'Dark Elf', 'tier': 5}
            ],
          },
        },
        officialSubcategories: const {'darkstone': 'material'},
      );

      expect(merged.length, 1);
      expect(merged.first['nameEs'], 'Nocturnita');
      expect(merged.first['nameEn'], 'Darkstone');
      expect(merged.first['subcategory'], 'material');
      expect(merged.first['icon'], 'https://playorna.com/static/img/materials/dark_stone.png');
      expect(merged.first['itemStats'], {'Ataque': '45'});
      expect((merged.first['droppedBy'] as List).length, 1);
    });
  });

  group('Forecast CSV Parser', () {
    test('parses Today, Tomorrow, and Catalog accurately', () {
      final sampleCsv = [
        ',Today\'s Date (December 13, 2026),,,,,,,,,Material,Anguish 1.0,Coral',
        ',,Anguish (1.0),"Darkstone, Stone",,,,,,,,',
        ',,Coral,"Mandrake, Titanium",,,,,,,,',
        ',Tomorrow\'s Stock (December 14, 2026),,,,,,,,,',
        ',,Anguish (1.0),"Wood, Bone",,,,,,,,',
        ',,ALL MISSING DATA,,,,,,,,,',
        ',,,,,,,,,,,Darkstone,Dec 15,Dec 20',
        ',,,,,,,,,,,Mandrake,N/A,Dec 18',
        ',,,,,,,,,,,Stone,Dec 16,Dec 19',
        ',,,,,,,,,,,Wood,Dec 14,Dec 22',
        ',,,,,,,,,,,Bone,Dec 14,Dec 25',
        ',,,,,,,,,,,Titanium,Dec 20,Dec 13',
        ',,,,,,,,,,,Mythril,Dec 17,Dec 21',
        ',,,,,,,,,,,Ortanite,Dec 19,Dec 24',
        ',,,,,,,,,,,Runestone,Dec 21,Dec 26',
      ].join('\n');

      final parsed = parseForecastCsv(
        sampleCsv,
        nowOverride: DateTime.utc(2026, 12, 13),
      );
      expect(parsed, isNotNull);
      expect(parsed!.today.guilds.length, 2);
      expect(parsed.today.guilds.first.materials, ['Darkstone', 'Stone']);
      expect(parsed.tomorrow.guilds.length, 1);
      expect(parsed.catalog.isNotEmpty, isTrue);
    });
  });

  group('Proofs Calculator (14 currencies + exact formula + reverse)', () {
    test('has all 14 guild currencies and exact baseRate / ceil / floor math', () {
      expect(proofCurrencies.length, 14);
      final baseRate = ProofsCalculator.calculateBaseRate(10, 'legendary');
      expect(baseRate, 115); // 10*10 + 3*5

      final monument = proofCurrencies.first; // rate 10
      final cost = ProofsCalculator.calculateCost(
        quantity: 10,
        materialBaseRate: baseRate,
        currency: monument,
      );
      expect(cost, 115); // ceil(10 * 10 * 115 / 100)

      final reverseMats = ProofsCalculator.calculateMaterialsFromProofs(
        proofAmount: 115,
        materialBaseRate: baseRate,
        currency: monument,
      );
      expect(reverseMats, 10);
    });
  });

  group('Assess Engine (Codex stats extraction + quality)', () {
    test('extracts positive assessable stats and classifies Ornate quality at Lv.10', () {
      final stats = AssessEngine.extractStats({
        'itemStats': {'Ataque': '100', 'Guardia': '10%', 'Crít': '4%'},
      });
      expect(stats.length, 2); // Crít excluded

      final res = AssessEngine.evaluate(
        level: 10, // mult = 1.9
        stats: [
          AssessStatInput(label: 'Ataque', baseValue: 100, enteredValue: 351.5), // 185%
        ],
        isEs: true,
      );
      expect(res, isNotNull);
      expect(res!.percent, closeTo(185.0, 0.1));
      expect(res.tierLabel, 'Ornado');
      expect(res.outOfRange, isFalse);
    });
  });

  group('Events Monthly Calendar Grid', () {
    test('builds 7-column weeks and includes all 7 official events including EXP Event', () {
      expect(officialOrnaEvents.length, 7);
      final weeks = buildEventsCalendarGrid(DateTime(2026, 12, 26));
      expect(weeks.isNotEmpty, isTrue);
      for (final w in weeks) {
        expect(w.length, 7);
      }
      final day26 = weeks.expand((w) => w).firstWhere((c) => c.isCurrentMonth && c.dayNumber == 26);
      expect(day26.events.any((e) => e.id == 'exp-event'), isTrue);
    });
  });

  group('NotificationsState iOS 48-alert safety cap', () {
    test('caps prioritized upcoming reminders to 48 chronological items', () {
      final now = DateTime.utc(2026, 12, 13, 12, 0);
      final many = <String, ScheduledReminderItem>{};
      for (var i = 0; i < 80; i++) {
        many['k$i'] = ScheduledReminderItem(
          id: i,
          type: 'custom_floor',
          key: 'k$i',
          title: 'T$i',
          body: 'B$i',
          targetTime: now.add(Duration(hours: 80 - i)),
        );
      }
      final st = NotificationsState(customFloorReminders: many);
      final top = st.prioritizedUpcoming(maxOsPending: 48, nowOverride: now);
      expect(top.length, 48);
      expect(top.first.targetTime, now.add(const Duration(hours: 1)));
      expect(top.last.targetTime, now.add(const Duration(hours: 48)));
    });
  });
}
