import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../features/towers/domain/towers_service.dart';
import '../settings/settings_provider.dart';
import '../timer/timer_provider.dart';

class ScheduledReminderItem {
  const ScheduledReminderItem({
    required this.id,
    required this.type,
    required this.key,
    required this.title,
    required this.body,
    required this.targetTime,
    this.guild,
    this.displayName,
  });

  final int id;
  final String type; // 'material' | 'tower50' | 'custom_floor'
  final String key;
  final String title;
  final String body;
  final DateTime targetTime;
  final String? guild;
  final String? displayName;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'key': key,
        'title': title,
        'body': body,
        'targetTime': targetTime.toIso8601String(),
        'guild': guild,
        'displayName': displayName,
      };

  factory ScheduledReminderItem.fromJson(Map<String, dynamic> json) =>
      ScheduledReminderItem(
        id: json['id'] as int,
        type: json['type'] as String? ?? 'material',
        key: json['key'] as String? ?? '',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        targetTime: DateTime.parse(json['targetTime'] as String),
        guild: json['guild'] as String?,
        displayName: json['displayName'] as String?,
      );
}

class NotificationsState {
  const NotificationsState({
    this.materialReminders = const {},
    this.tower50Reminders = const {},
    this.customFloorReminders = const {},
    this.allTowers50Enabled = false,
    this.customFloors = const [],
  });

  final Map<String, ScheduledReminderItem> materialReminders;
  final Map<String, ScheduledReminderItem> tower50Reminders;
  final Map<String, ScheduledReminderItem> customFloorReminders;
  final bool allTowers50Enabled;
  final List<int> customFloors;

  bool hasMaterialReminder(String rawName) =>
      materialReminders.containsKey(rawName.trim().toLowerCase());

  bool hasTower50Reminder(TowerKind kind) =>
      tower50Reminders.containsKey(kind.name);

  /// Returns the top [maxOsPending] upcoming reminders sorted chronologically.
  /// Enforces iOS UNUserNotificationCenter's 64-notification hard cap with safety margin.
  List<ScheduledReminderItem> prioritizedUpcoming({
    int maxOsPending = 48,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    final all = <ScheduledReminderItem>[
      ...materialReminders.values,
      ...tower50Reminders.values,
      ...customFloorReminders.values,
    ].where((r) => r.targetTime.isAfter(now)).toList();

    all.sort((a, b) => a.targetTime.compareTo(b.targetTime));
    if (all.length > maxOsPending) {
      return all.sublist(0, maxOsPending);
    }
    return all;
  }

  NotificationsState copyWith({
    Map<String, ScheduledReminderItem>? materialReminders,
    Map<String, ScheduledReminderItem>? tower50Reminders,
    Map<String, ScheduledReminderItem>? customFloorReminders,
    bool? allTowers50Enabled,
    List<int>? customFloors,
  }) {
    return NotificationsState(
      materialReminders: materialReminders ?? this.materialReminders,
      tower50Reminders: tower50Reminders ?? this.tower50Reminders,
      customFloorReminders: customFloorReminders ?? this.customFloorReminders,
      allTowers50Enabled: allTowers50Enabled ?? this.allTowers50Enabled,
      customFloors: customFloors ?? this.customFloors,
    );
  }
}

class NotificationsNotifier extends Notifier<NotificationsState> {
  static const _kMat = 'lastresources_material_reminders';
  static const _kTow = 'lastresources_tower_reminders';
  static const _kCf = 'lastresources_tower_custom_floor_reminders';
  static const _kAll50 = 'lastresources_all_towers_50_notify';
  static const _kFloors = 'lastresources_tower_custom_floors';
  static const int maxOsNotifications = 48;

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _pluginReady = false;

  @override
  NotificationsState build() {
    final loaded = _loadFromPrefs();
    Future.microtask(() async {
      await _initPlugin();
      await _syncOsAndWidget();
    });
    return loaded;
  }

  NotificationsState _loadFromPrefs() {
    final prefs = ref.read(sharedPreferencesProvider);
    Map<String, ScheduledReminderItem> decodeMap(String key) {
      final raw = prefs.getString(key);
      if (raw == null) return const {};
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        return map.map(
          (k, v) => MapEntry(k, ScheduledReminderItem.fromJson(v as Map<String, dynamic>)),
        );
      } catch (_) {
        return const {};
      }
    }

    final floorsRaw = prefs.getStringList(_kFloors) ?? const [];
    final floors = floorsRaw.map(int.tryParse).whereType<int>().toList()..sort();

    return NotificationsState(
      materialReminders: decodeMap(_kMat),
      tower50Reminders: decodeMap(_kTow),
      customFloorReminders: decodeMap(_kCf),
      allTowers50Enabled: prefs.getBool(_kAll50) ?? false,
      customFloors: floors,
    );
  }

  Future<void> _initPlugin() async {
    if (_pluginReady || kIsWeb) return;
    try {
      tz.initializeTimeZones();
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const windowsInit = WindowsInitializationSettings(
        appName: 'LastResources',
        appUserModelId: 'com.lastresources.app',
        guid: '8f3e9c1a-4b2d-4c7e-9a10-7c2f9b6d4e11',
      );
      await _plugin.initialize(
        const InitializationSettings(
          android: androidInit,
          iOS: darwinInit,
          windows: windowsInit,
        ),
      );
      _pluginReady = true;
    } catch (_) {
      // Safe fallback in unit tests or headless environments
    }
  }

  int _stableId(String seed) => seed.hashCode.abs() % 2147483000;

  Future<void> scheduleMaterialReminder({
    required String rawName,
    required String displayName,
    required String guildName,
    required int daysUntil,
    required bool isEs,
  }) async {
    final key = rawName.trim().toLowerCase();
    final nextReset = TimerEngine.nextResetUtc(DateTime.now());
    final targetUtc = nextReset.add(Duration(days: (daysUntil - 1).clamp(0, 365)));
    final item = ScheduledReminderItem(
      id: _stableId('mat:$key'),
      type: 'material',
      key: key,
      title: isEs ? '¡$displayName disponible!' : '$displayName is in stock!',
      body: isEs
          ? 'Disponible hoy en el gremio $guildName.'
          : 'Available today in $guildName guild.',
      targetTime: targetUtc.toLocal(),
      guild: guildName,
      displayName: displayName,
    );
    final updated = Map<String, ScheduledReminderItem>.from(state.materialReminders)
      ..[key] = item;
    state = state.copyWith(materialReminders: updated);
    await _persistAndSync();
  }

  Future<void> cancelMaterialReminder(String rawName) async {
    final key = rawName.trim().toLowerCase();
    final updated = Map<String, ScheduledReminderItem>.from(state.materialReminders)
      ..remove(key);
    state = state.copyWith(materialReminders: updated);
    await _persistAndSync();
  }

  Future<void> scheduleTower50Reminder({
    required TowerKind kind,
    required String towerTitle,
    required DateTime targetDate,
    required bool isEs,
  }) async {
    final item = ScheduledReminderItem(
      id: _stableId('tower50:${kind.name}'),
      type: 'tower50',
      key: kind.name,
      title: isEs ? '¡$towerTitle en Piso 50!' : '$towerTitle reached Floor 50!',
      body: isEs
          ? 'Ya puedes escalar $towerTitle al máximo (50F).'
          : '$towerTitle is now active at 50 floors.',
      targetTime: targetDate.toLocal(),
      displayName: towerTitle,
    );
    final updated = Map<String, ScheduledReminderItem>.from(state.tower50Reminders)
      ..[kind.name] = item;
    state = state.copyWith(tower50Reminders: updated);
    await _persistAndSync();
  }

  Future<void> cancelTower50Reminder(TowerKind kind) async {
    final updated = Map<String, ScheduledReminderItem>.from(state.tower50Reminders)
      ..remove(kind.name);
    state = state.copyWith(tower50Reminders: updated);
    await _persistAndSync();
  }

  Future<void> setAllTowers50Enabled(bool enabled, {required bool isEs}) async {
    final updated = Map<String, ScheduledReminderItem>.from(state.tower50Reminders);
    if (enabled) {
      final towers = TowersEngine.getTowers(isEs: isEs);
      for (final t in towers) {
        if (t.next50Date != null) {
          updated[t.meta.kind.name] = ScheduledReminderItem(
            id: _stableId('tower50:${t.meta.kind.name}'),
            type: 'tower50',
            key: t.meta.kind.name,
            title: isEs ? '¡${t.title} en Piso 50!' : '${t.title} reached Floor 50!',
            body: isEs
                ? 'Ya puedes escalar ${t.title} al máximo (50F).'
                : '${t.title} is now active at 50 floors.',
            targetTime: t.next50Date!.toLocal(),
            displayName: t.title,
          );
        }
      }
    } else {
      updated.clear();
    }
    state = state.copyWith(allTowers50Enabled: enabled, tower50Reminders: updated);
    await _persistAndSync();
  }

  Future<void> addCustomFloor(int floor, {required bool isEs}) async {
    if (floor < 16 || floor > 49) return;
    final set = {...state.customFloors, floor}.toList()..sort();
    await _rebuildCustomFloorReminders(set, isEs: isEs);
  }

  Future<void> removeCustomFloor(int floor, {required bool isEs}) async {
    final list = state.customFloors.where((f) => f != floor).toList();
    await _rebuildCustomFloorReminders(list, isEs: isEs);
  }

  Future<void> _rebuildCustomFloorReminders(List<int> floors, {required bool isEs}) async {
    final map = <String, ScheduledReminderItem>{};
    for (final floor in floors) {
      for (final kind in TowerKind.values) {
        final meta = TowersEngine.metas[kind]!;
        final title = isEs ? 'Torre de ${meta.name}' : 'Tower of ${meta.name}';
        final dates = TowersEngine.findNextFloorDates(kind, floor, count: 2);
        for (var i = 0; i < dates.length; i++) {
          final key = '${kind.name}_${floor}_$i';
          map[key] = ScheduledReminderItem(
            id: _stableId('cf:$key'),
            type: 'custom_floor',
            key: key,
            title: isEs ? '$title alcanzó Piso $floor' : '$title reached Floor $floor',
            body: isEs
                ? 'Tu alerta personalizada de piso $floor está activa.'
                : 'Your custom floor $floor alert is now active.',
            targetTime: dates[i].toLocal(),
            displayName: title,
          );
        }
      }
    }
    state = state.copyWith(customFloors: floors, customFloorReminders: map);
    await _persistAndSync();
  }

  Future<void> _persistAndSync() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      _kMat,
      jsonEncode(state.materialReminders.map((k, v) => MapEntry(k, v.toJson()))),
    );
    await prefs.setString(
      _kTow,
      jsonEncode(state.tower50Reminders.map((k, v) => MapEntry(k, v.toJson()))),
    );
    await prefs.setString(
      _kCf,
      jsonEncode(state.customFloorReminders.map((k, v) => MapEntry(k, v.toJson()))),
    );
    await prefs.setBool(_kAll50, state.allTowers50Enabled);
    await prefs.setStringList(_kFloors, state.customFloors.map((e) => '$e').toList());
    await _syncOsAndWidget();
  }

  Future<void> _syncOsAndWidget() async {
    await _syncOsNotifications();
    await syncHomeWidget();
  }

  Future<void> _syncOsNotifications() async {
    if (!_pluginReady || kIsWeb) return;
    try {
      await _plugin.cancelAll();
      final upcoming = state.prioritizedUpcoming(maxOsPending: maxOsNotifications);
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'lastresources_alerts',
          'LastResources Alerts',
          channelDescription: 'Material & Celestial Tower reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );

      for (final item in upcoming) {
        if (Platform.isAndroid || Platform.isIOS) {
          final tzDate = tz.TZDateTime.from(item.targetTime.toUtc(), tz.UTC);
          await _plugin.zonedSchedule(
            item.id,
            item.title,
            item.body,
            tzDate,
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
    } catch (_) {
      // Non-fatal on unsupported platforms
    }
  }

  Future<void> syncHomeWidget() async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return;
    try {
      final isEs = ref.read(settingsProvider).isEs;
      final towers = TowersEngine.getTowers(isEs: isEs);
      towers.sort((a, b) => b.currentFloor.compareTo(a.currentFloor));
      final top = towers.first;

      await HomeWidget.saveWidgetData<String>('tower_name', top.title);
      await HomeWidget.saveWidgetData<int>('tower_floor', top.currentFloor);
      await HomeWidget.saveWidgetData<String>('tower_time', top.timeUntil50);

      final matReminders = state.materialReminders.values
          .where((r) => r.targetTime.isAfter(DateTime.now()))
          .toList()
        ..sort((a, b) => a.targetTime.compareTo(b.targetTime));

      if (matReminders.isNotEmpty) {
        final nextMat = matReminders.first;
        final hours = nextMat.targetTime.difference(DateTime.now()).inHours;
        final timeStr = hours >= 24 ? '${hours ~/ 24}d ${hours % 24}h' : '${hours}h';
        await HomeWidget.saveWidgetData<bool>('mat_active', true);
        await HomeWidget.saveWidgetData<String>('mat_name', nextMat.displayName ?? nextMat.key);
        await HomeWidget.saveWidgetData<String>('mat_guild', nextMat.guild ?? '');
        await HomeWidget.saveWidgetData<String>('mat_time', timeStr);
      } else {
        await HomeWidget.saveWidgetData<bool>('mat_active', false);
      }

      await HomeWidget.updateWidget(
        androidName: 'LastResourcesWidgetProvider',
        iOSName: 'LastResourcesWidget',
      );
    } catch (_) {
      // Widget update is best-effort
    }
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, NotificationsState>(
  NotificationsNotifier.new,
);
