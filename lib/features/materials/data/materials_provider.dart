import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/timer/timer_provider.dart';
import '../domain/material_models.dart';
import '../domain/material_utils.dart';
import 'forecast_csv_parser.dart';

class MaterialsState {
  const MaterialsState({
    this.today,
    this.tomorrow,
    this.catalog = const [],
    this.lastUpdated,
    this.isLoading = false,
    this.errorMessage,
  });

  final DayForecast? today;
  final DayForecast? tomorrow;
  final List<MaterialSearchResult> catalog;
  final DateTime? lastUpdated;
  final bool isLoading;
  final String? errorMessage;

  MaterialsState copyWith({
    DayForecast? today,
    DayForecast? tomorrow,
    List<MaterialSearchResult>? catalog,
    DateTime? lastUpdated,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MaterialsState(
      today: today ?? this.today,
      tomorrow: tomorrow ?? this.tomorrow,
      catalog: catalog ?? this.catalog,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class MaterialsNotifier extends Notifier<MaterialsState> {
  static const _forecastUrl =
      'https://docs.google.com/spreadsheets/d/1gWTEeQnFlNePLTOLCbrzyMWljJjR01L84z2tpeaOAi8/export?format=csv&gid=1635134007';
  static const _cacheTodayKey = 'orna_today_forecast';
  static const _cacheTomorrowKey = 'orna_tomorrow_forecast';
  static const _cacheCatalogKey = 'orna_materials_catalog';
  static const _lastUpdatedKey = 'orna_materials_last_updated';

  late final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 15),
      followRedirects: true,
      maxRedirects: 5,
      responseType: ResponseType.plain,
    ),
  );

  Timer? _autoRefreshTimer;

  @override
  MaterialsState build() {
    _autoRefreshTimer?.cancel();

    // Listen for daily reset wrap-around to refresh 30s later
    ref.listen<int>(
      timerProvider.select((t) => t.resetTick),
      (prev, next) {
        if (prev != null && next > prev) {
          Future<void>.delayed(const Duration(seconds: 30), refresh);
        }
      },
    );

    _autoRefreshTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      refresh(silent: true);
    });
    ref.onDispose(() {
      _autoRefreshTimer?.cancel();
      _dio.close();
    });

    final initial = _loadFromCache();
    // Load material translations and fetch live data asynchronously
    Future.microtask(() async {
      await MaterialTranslator.instance.ensureLoaded();
      await refresh(silent: initial.today != null);
    });

    return initial.today != null
        ? initial
        : initial.copyWith(isLoading: true);
  }

  MaterialsState _loadFromCache() {
    final prefs = ref.read(sharedPreferencesProvider);
    DayForecast? today;
    DayForecast? tomorrow;
    List<MaterialSearchResult> catalog = const [];
    DateTime? lastUpdated;

    try {
      final rawToday = prefs.getString(_cacheTodayKey);
      if (rawToday != null) {
        today = DayForecast.fromJson(jsonDecode(rawToday) as Map<String, dynamic>);
      }
      final rawTomorrow = prefs.getString(_cacheTomorrowKey);
      if (rawTomorrow != null) {
        tomorrow = DayForecast.fromJson(jsonDecode(rawTomorrow) as Map<String, dynamic>);
      }
      final rawCatalog = prefs.getString(_cacheCatalogKey);
      if (rawCatalog != null) {
        final list = jsonDecode(rawCatalog) as List<dynamic>;
        catalog = list
            .map((e) => MaterialSearchResult.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      final rawDate = prefs.getString(_lastUpdatedKey);
      if (rawDate != null) {
        lastUpdated = DateTime.tryParse(rawDate);
      }
    } catch (_) {
      // Ignore corrupt cache and refresh from network
    }

    return MaterialsState(
      today: today,
      tomorrow: tomorrow,
      catalog: catalog,
      lastUpdated: lastUpdated,
    );
  }

  Future<void> refresh({bool silent = false}) async {
    if (!silent) {
      state = state.copyWith(isLoading: true, clearError: true);
    }
    try {
      final resp = await _dio.get<String>(_forecastUrl);
      final csvText = resp.data ?? '';
      final parsed = await Isolate.run(() => parseForecastCsv(csvText));
      if (parsed == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      final now = DateTime.now();
      state = state.copyWith(
        today: parsed.today,
        tomorrow: parsed.tomorrow,
        catalog: parsed.catalog,
        lastUpdated: now,
        isLoading: false,
        clearError: true,
      );

      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString(_cacheTodayKey, jsonEncode(parsed.today.toJson()));
      await prefs.setString(_cacheTomorrowKey, jsonEncode(parsed.tomorrow.toJson()));
      await prefs.setString(
        _cacheCatalogKey,
        jsonEncode(parsed.catalog.map((c) => c.toJson()).toList()),
      );
      await prefs.setString(_lastUpdatedKey, now.toIso8601String());
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: state.today == null ? e.toString() : null,
      );
    }
  }

  MaterialSearchResult? searchMaterial(String rawName) {
    final search = rawName.trim().toLowerCase();
    for (final item in state.catalog) {
      if (item.materialName.toLowerCase() == search) return item;
    }
    return null;
  }
}

final materialsProvider = NotifierProvider<MaterialsNotifier, MaterialsState>(
  MaterialsNotifier.new,
);
