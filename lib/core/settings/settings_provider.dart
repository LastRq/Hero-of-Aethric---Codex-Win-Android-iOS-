import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/codex_theme.dart';

class LanguageOption {
  const LanguageOption({
    required this.code,
    required this.name,
    required this.subname,
    required this.flag,
  });

  final String code;
  final String name;
  final String subname;
  final String flag;
}

const List<LanguageOption> availableLanguages = [
  LanguageOption(code: 'en-US', name: 'English (US)', subname: 'United States', flag: '🇺🇸'),
  LanguageOption(code: 'en-GB', name: 'English (UK)', subname: 'United Kingdom', flag: '🇬🇧'),
  LanguageOption(code: 'en-CA', name: 'English (CA)', subname: 'Canada', flag: '🇨🇦'),
  LanguageOption(code: 'en-AU', name: 'English (AU)', subname: 'Australia', flag: '🇦🇺'),
  LanguageOption(code: 'fr', name: 'Français', subname: 'French', flag: '🇫🇷'),
  LanguageOption(code: 'es', name: 'Español', subname: 'Spanish', flag: '🇪🇸'),
  LanguageOption(code: 'ru', name: 'Русский', subname: 'Russian', flag: '🇷🇺'),
  LanguageOption(code: 'uk', name: 'Українська', subname: 'Ukrainian', flag: '🇺🇦'),
  LanguageOption(code: 'de', name: 'Deutsch', subname: 'German', flag: '🇩🇪'),
  LanguageOption(code: 'it', name: 'Italiano', subname: 'Italian', flag: '🇮🇹'),
  LanguageOption(code: 'pt-BR', name: 'Português (Brasil)', subname: 'Portuguese (BR)', flag: '🇧🇷'),
  LanguageOption(code: 'cs', name: 'Čeština', subname: 'Czech', flag: '🇨🇿'),
  LanguageOption(code: 'pl', name: 'Polski', subname: 'Polish', flag: '🇵🇱'),
  LanguageOption(code: 'ja', name: '日本語', subname: 'Japanese', flag: '🇯🇵'),
  LanguageOption(code: 'vi', name: 'Tiếng Việt', subname: 'Vietnamese', flag: '🇻🇳'),
  LanguageOption(code: 'id', name: 'Bahasa Indonesia', subname: 'Indonesian', flag: '🇮🇩'),
  LanguageOption(code: 'zh-TW', name: '繁體中文', subname: 'Traditional Chinese', flag: '🇹🇼'),
  LanguageOption(code: 'zh-CN', name: '简体中文', subname: 'Simplified Chinese', flag: '🇨🇳'),
  LanguageOption(code: 'ko', name: '한국어', subname: 'Korean', flag: '🇰🇷'),
  LanguageOption(code: 'nl', name: 'Nederlands', subname: 'Dutch', flag: '🇳🇱'),
  LanguageOption(code: 'nb', name: 'Norsk bokmål', subname: 'Norwegian', flag: '🇳🇴'),
  LanguageOption(code: 'hu', name: 'Magyar', subname: 'Hungarian', flag: '🇭🇺'),
];

class SettingsState {
  const SettingsState({
    required this.lang,
    required this.themeMode,
    required this.materialsGridView,
  });

  final String lang;
  final AppThemeMode themeMode;
  final bool materialsGridView;

  bool get isEs => lang == 'es' || lang.startsWith('es-');

  LanguageOption get languageOption {
    return availableLanguages.firstWhere(
      (l) => l.code == lang || l.code.startsWith(lang),
      orElse: () => availableLanguages[5], // Español
    );
  }

  SettingsState copyWith({
    String? lang,
    AppThemeMode? themeMode,
    bool? materialsGridView,
  }) {
    return SettingsState(
      lang: lang ?? this.lang,
      themeMode: themeMode ?? this.themeMode,
      materialsGridView: materialsGridView ?? this.materialsGridView,
    );
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main()');
});

class SettingsNotifier extends Notifier<SettingsState> {
  static const _langKey = 'lastcodex_lang';
  static const _themeKey = 'lastcodex_theme';
  static const _viewModeKey = 'lastresources_materials_grid';

  @override
  SettingsState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedLang = prefs.getString(_langKey) ?? 'es';
    final savedTheme = AppThemeMode.fromKey(prefs.getString(_themeKey));
    final savedGrid = prefs.getBool(_viewModeKey) ?? false;
    return SettingsState(
      lang: savedLang,
      themeMode: savedTheme,
      materialsGridView: savedGrid,
    );
  }

  Future<void> setLanguage(String code) async {
    state = state.copyWith(lang: code);
    await ref.read(sharedPreferencesProvider).setString(_langKey, code);
  }

  Future<void> setTheme(AppThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(sharedPreferencesProvider).setString(_themeKey, mode.storageKey);
  }

  Future<void> toggleMaterialsViewMode() async {
    final next = !state.materialsGridView;
    state = state.copyWith(materialsGridView: next);
    await ref.read(sharedPreferencesProvider).setBool(_viewModeKey, next);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
