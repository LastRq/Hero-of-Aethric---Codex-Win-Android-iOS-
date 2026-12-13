import 'package:flutter/material.dart';

enum AppThemeMode {
  codexDark('codex-dark'),
  amoled('amoled'),
  light('light'),
  sakura('sakura');

  const AppThemeMode(this.storageKey);
  final String storageKey;

  static AppThemeMode fromKey(String? key) {
    return AppThemeMode.values.firstWhere(
      (e) => e.storageKey == key,
      orElse: () => AppThemeMode.codexDark,
    );
  }
}

@immutable
class CodexThemeTokens extends ThemeExtension<CodexThemeTokens> {
  const CodexThemeTokens({
    required this.mode,
    required this.background,
    required this.backgroundBottom,
    required this.radialGlowColor,
    required this.toolbarBg,
    required this.boxBg,
    required this.pillBg,
    required this.pillHoverBg,
    required this.lineColor,
    required this.lineHoverColor,
    required this.gold,
    required this.goldBright,
    required this.textLight,
    required this.textMuted,
    required this.navBarBg,
    required this.navBarBorder,
    required this.navIconInactive,
    required this.navIconActive,
    required this.countdownBg,
    required this.cardShadow,
    required this.isDark,
  });

  final AppThemeMode mode;
  final Color background;
  final Color backgroundBottom;
  final Color radialGlowColor;
  final Color toolbarBg;
  final Color boxBg;
  final Color pillBg;
  final Color pillHoverBg;
  final Color lineColor;
  final Color lineHoverColor;
  final Color gold;
  final Color goldBright;
  final Color textLight;
  final Color textMuted;
  final Color navBarBg;
  final Color navBarBorder;
  final Color navIconInactive;
  final Color navIconActive;
  final Color countdownBg;
  final Color cardShadow;
  final bool isDark;

  static const codexDark = CodexThemeTokens(
    mode: AppThemeMode.codexDark,
    background: Color(0xFF1F1F1F),
    backgroundBottom: Color(0xFF171717),
    radialGlowColor: Color(0x14BDA545),
    toolbarBg: Color(0xFF1F1F1F),
    boxBg: Color(0xFF2A2826),
    pillBg: Color(0xFF1C1B1A),
    pillHoverBg: Color(0xFF252320),
    lineColor: Color(0x38BDA545),
    lineHoverColor: Color(0xFFBDA545),
    gold: Color(0xFFBDA545),
    goldBright: Color(0xFFF0A500),
    textLight: Color(0xFFF9E8DB),
    textMuted: Color(0xFFBBACA0),
    navBarBg: Color(0xF21C1B19),
    navBarBorder: Color(0x59BDA545),
    navIconInactive: Color(0xFF8C837A),
    navIconActive: Color(0xFFF0A500),
    countdownBg: Color(0x992A2826),
    cardShadow: Color(0x66000000),
    isDark: true,
  );

  static const amoled = CodexThemeTokens(
    mode: AppThemeMode.amoled,
    background: Color(0xFF000000),
    backgroundBottom: Color(0xFF000000),
    radialGlowColor: Colors.transparent,
    toolbarBg: Color(0xFF000000),
    boxBg: Color(0xFF0A0A0A),
    pillBg: Color(0xFF050505),
    pillHoverBg: Color(0xFF141414),
    lineColor: Color(0x42BDA545),
    lineHoverColor: Color(0xFFBDA545),
    gold: Color(0xFFBDA545),
    goldBright: Color(0xFFF0A500),
    textLight: Color(0xFFF9E8DB),
    textMuted: Color(0xFFBBACA0),
    navBarBg: Color(0xFA000000),
    navBarBorder: Color(0x59BDA545),
    navIconInactive: Color(0xFF8C837A),
    navIconActive: Color(0xFFF0A500),
    countdownBg: Color(0xFF080808),
    cardShadow: Color(0xE6000000),
    isDark: true,
  );

  static const light = CodexThemeTokens(
    mode: AppThemeMode.light,
    background: Color(0xFFF7F3EB),
    backgroundBottom: Color(0xFFECE5DA),
    radialGlowColor: Color(0x1FBDA545),
    toolbarBg: Color(0xFFFAF7F2),
    boxBg: Color(0xFFFFFFFF),
    pillBg: Color(0xFFECE5DC),
    pillHoverBg: Color(0xFFE1D8CC),
    lineColor: Color(0x47A08228),
    lineHoverColor: Color(0xFFBDA545),
    gold: Color(0xFF967828),
    goldBright: Color(0xFF946E09),
    textLight: Color(0xFF24211E),
    textMuted: Color(0xFF6E655C),
    navBarBg: Color(0xF5FFFFFF),
    navBarBorder: Color(0x52A08228),
    navIconInactive: Color(0xFF6A6055),
    navIconActive: Color(0xFF946E09),
    countdownBg: Color(0xFFFFFFFF),
    cardShadow: Color(0x14503C14),
    isDark: false,
  );

  static const sakura = CodexThemeTokens(
    mode: AppThemeMode.sakura,
    background: Color(0xFFFBF5F7),
    backgroundBottom: Color(0xFFFAEDF1),
    radialGlowColor: Color(0x2EFBB0C4),
    toolbarBg: Color(0xFFFFF8FA),
    boxBg: Color(0xFFFFFFFF),
    pillBg: Color(0xFFF8ECF0),
    pillHoverBg: Color(0xFFF2DDE4),
    lineColor: Color(0x73EEAAC0),
    lineHoverColor: Color(0xFFEEAAC0),
    gold: Color(0xFF965357),
    goldBright: Color(0xFF965357),
    textLight: Color(0xFF352125),
    textMuted: Color(0xFF878793),
    navBarBg: Color(0xF5FFF8FA),
    navBarBorder: Color(0x73EEAAC0),
    navIconInactive: Color(0xFF878793),
    navIconActive: Color(0xFF965357),
    countdownBg: Color(0xFFFFFFFF),
    cardShadow: Color(0x14965357),
    isDark: false,
  );

  static CodexThemeTokens forMode(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.codexDark:
        return codexDark;
      case AppThemeMode.amoled:
        return amoled;
      case AppThemeMode.light:
        return light;
      case AppThemeMode.sakura:
        return sakura;
    }
  }

  @override
  CodexThemeTokens copyWith({
    AppThemeMode? mode,
    Color? background,
    Color? backgroundBottom,
    Color? radialGlowColor,
    Color? toolbarBg,
    Color? boxBg,
    Color? pillBg,
    Color? pillHoverBg,
    Color? lineColor,
    Color? lineHoverColor,
    Color? gold,
    Color? goldBright,
    Color? textLight,
    Color? textMuted,
    Color? navBarBg,
    Color? navBarBorder,
    Color? navIconInactive,
    Color? navIconActive,
    Color? countdownBg,
    Color? cardShadow,
    bool? isDark,
  }) {
    return CodexThemeTokens(
      mode: mode ?? this.mode,
      background: background ?? this.background,
      backgroundBottom: backgroundBottom ?? this.backgroundBottom,
      radialGlowColor: radialGlowColor ?? this.radialGlowColor,
      toolbarBg: toolbarBg ?? this.toolbarBg,
      boxBg: boxBg ?? this.boxBg,
      pillBg: pillBg ?? this.pillBg,
      pillHoverBg: pillHoverBg ?? this.pillHoverBg,
      lineColor: lineColor ?? this.lineColor,
      lineHoverColor: lineHoverColor ?? this.lineHoverColor,
      gold: gold ?? this.gold,
      goldBright: goldBright ?? this.goldBright,
      textLight: textLight ?? this.textLight,
      textMuted: textMuted ?? this.textMuted,
      navBarBg: navBarBg ?? this.navBarBg,
      navBarBorder: navBarBorder ?? this.navBarBorder,
      navIconInactive: navIconInactive ?? this.navIconInactive,
      navIconActive: navIconActive ?? this.navIconActive,
      countdownBg: countdownBg ?? this.countdownBg,
      cardShadow: cardShadow ?? this.cardShadow,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  CodexThemeTokens lerp(ThemeExtension<CodexThemeTokens>? other, double t) {
    if (other is! CodexThemeTokens) return this;
    return CodexThemeTokens(
      mode: t < 0.5 ? mode : other.mode,
      background: Color.lerp(background, other.background, t)!,
      backgroundBottom: Color.lerp(backgroundBottom, other.backgroundBottom, t)!,
      radialGlowColor: Color.lerp(radialGlowColor, other.radialGlowColor, t)!,
      toolbarBg: Color.lerp(toolbarBg, other.toolbarBg, t)!,
      boxBg: Color.lerp(boxBg, other.boxBg, t)!,
      pillBg: Color.lerp(pillBg, other.pillBg, t)!,
      pillHoverBg: Color.lerp(pillHoverBg, other.pillHoverBg, t)!,
      lineColor: Color.lerp(lineColor, other.lineColor, t)!,
      lineHoverColor: Color.lerp(lineHoverColor, other.lineHoverColor, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldBright: Color.lerp(goldBright, other.goldBright, t)!,
      textLight: Color.lerp(textLight, other.textLight, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      navBarBg: Color.lerp(navBarBg, other.navBarBg, t)!,
      navBarBorder: Color.lerp(navBarBorder, other.navBarBorder, t)!,
      navIconInactive: Color.lerp(navIconInactive, other.navIconInactive, t)!,
      navIconActive: Color.lerp(navIconActive, other.navIconActive, t)!,
      countdownBg: Color.lerp(countdownBg, other.countdownBg, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

ThemeData buildCodexThemeData(AppThemeMode mode) {
  final tokens = CodexThemeTokens.forMode(mode);
  final brightness = tokens.isDark ? Brightness.dark : Brightness.light;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'MerriweatherSans',
    scaffoldBackgroundColor: tokens.background,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: tokens.gold,
      onPrimary: Colors.black,
      secondary: tokens.goldBright,
      onSecondary: Colors.black,
      tertiary: const Color(0xFF4FC3F7),
      onTertiary: Colors.black,
      error: const Color(0xFFC5000F),
      onError: Colors.white,
      surface: tokens.boxBg,
      onSurface: tokens.textLight,
      outline: tokens.lineColor,
    ),
    textTheme: TextTheme(
      displayLarge: TextStyle(fontFamily: 'Cinzel', color: tokens.gold, fontWeight: FontWeight.w700),
      headlineMedium: TextStyle(fontFamily: 'Cinzel', color: tokens.textLight, fontWeight: FontWeight.w700, letterSpacing: 0.6),
      titleLarge: TextStyle(fontFamily: 'Cinzel', color: tokens.gold, fontWeight: FontWeight.w700, letterSpacing: 0.6),
      titleMedium: TextStyle(fontFamily: 'Cinzel', color: tokens.textLight, fontWeight: FontWeight.w600, letterSpacing: 0.4),
      bodyLarge: TextStyle(color: tokens.textLight, fontSize: 15),
      bodyMedium: TextStyle(color: tokens.textLight, fontSize: 13.5),
      bodySmall: TextStyle(color: tokens.textMuted, fontSize: 12),
    ),
    cardTheme: CardThemeData(
      color: tokens.boxBg,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: tokens.lineColor),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: tokens.boxBg,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: tokens.lineColor),
      ),
    ),
    extensions: [tokens],
  );
}

extension CodexThemeContext on BuildContext {
  CodexThemeTokens get codex =>
      Theme.of(this).extension<CodexThemeTokens>() ?? CodexThemeTokens.codexDark;
}
