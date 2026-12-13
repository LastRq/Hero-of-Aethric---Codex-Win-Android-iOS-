import '../domain/material_models.dart';

/// Pure Dart RFC-4180 CSV line parser matching `materials.service.ts` 1:1.
List<String> parseCsvLine(String line) {
  final fields = <String>[];
  final current = StringBuffer();
  var inQuotes = false;

  for (var i = 0; i < line.length; i++) {
    final char = line[i];
    if (inQuotes) {
      if (char == '"') {
        if (i + 1 < line.length && line[i + 1] == '"') {
          current.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        current.write(char);
      }
    } else {
      if (char == '"') {
        inQuotes = true;
      } else if (char == ',') {
        fields.add(current.toString());
        current.clear();
      } else {
        current.write(char);
      }
    }
  }
  fields.add(current.toString());
  return fields;
}

const Map<String, int> _monthMap = {
  'jan': 1, 'january': 1,
  'feb': 2, 'february': 2,
  'mar': 3, 'march': 3,
  'apr': 4, 'april': 4,
  'may': 5,
  'jun': 6, 'june': 6,
  'jul': 7, 'july': 7,
  'aug': 8, 'august': 8,
  'sep': 9, 'sept': 9, 'september': 9,
  'oct': 10, 'october': 10,
  'nov': 11, 'november': 11,
  'dec': 12, 'december': 12,
};

DateTime? _parseMonthDayUtc(String raw, int year) {
  final cleaned = raw.replaceAll(',', ' ').trim();
  final parts = cleaned.split(RegExp(r'\s+'));
  if (parts.length < 2) return null;

  int? month = _monthMap[parts[0].toLowerCase()];
  int? day = int.tryParse(parts[1].replaceAll(RegExp(r'[^0-9]'), ''));

  if (month == null) {
    day = int.tryParse(parts[0].replaceAll(RegExp(r'[^0-9]'), ''));
    month = _monthMap[parts[1].toLowerCase()];
  }
  if (month == null || day == null || day < 1 || day > 31) return null;
  return DateTime.utc(year, month, day);
}

/// Parses the Google Sheets Guild Forecast CSV into Today, Tomorrow, and full Catalog.
/// Safe to execute inside `Isolate.run()`.
ParsedForecastBundle? parseForecastCsv(String csvText, {DateTime? nowOverride}) {
  final lines = csvText.split(RegExp(r'\r?\n'));
  if (lines.length < 15) return null;

  var todayIdx = -1;
  var tomorrowIdx = -1;
  var todayTitle = "Today's Date";
  var tomorrowTitle = "Tomorrow's Stock";

  for (var i = 0; i < lines.length; i++) {
    if (lines[i].contains("Today's Date")) {
      todayIdx = i;
      final f = parseCsvLine(lines[i]);
      if (f.length > 1 && f[1].trim().isNotEmpty) {
        todayTitle = f[1].trim();
      }
    }
    if (lines[i].contains("Tomorrow's Stock")) {
      tomorrowIdx = i;
      final f = parseCsvLine(lines[i]);
      if (f.length > 1 && f[1].trim().isNotEmpty) {
        tomorrowTitle = f[1].trim();
      }
    }
  }

  // 1. TODAY guilds
  final todayGuilds = <GuildStock>[];
  if (todayIdx != -1 && tomorrowIdx != -1) {
    for (var i = todayIdx + 1; i < tomorrowIdx; i++) {
      final f = parseCsvLine(lines[i]);
      final guild = f.length > 2 ? f[2].trim() : '';
      final matsStr = f.length > 3 ? f[3].trim() : '';
      if (guild.isNotEmpty && matsStr.isNotEmpty) {
        final mats = matsStr
            .split(',')
            .map((m) => m.trim())
            .where((m) => m.isNotEmpty)
            .toList();
        todayGuilds.add(GuildStock(guildName: guild, materials: mats));
      }
    }
  }

  // 2. TOMORROW guilds
  final tomorrowGuilds = <GuildStock>[];
  if (tomorrowIdx != -1) {
    for (var i = tomorrowIdx + 1; i < lines.length; i++) {
      final line = lines[i];
      if (line.contains('ALL MISSING DATA') || line.contains('We are 99.9% done')) {
        break;
      }
      final f = parseCsvLine(line);
      final guild = f.length > 2 ? f[2].trim() : '';
      final matsStr = f.length > 3 ? f[3].trim() : '';
      if (guild.isNotEmpty && matsStr.isNotEmpty) {
        final mats = matsStr
            .split(',')
            .map((m) => m.trim())
            .where((m) => m.isNotEmpty)
            .toList();
        tomorrowGuilds.add(GuildStock(guildName: guild, materials: mats));
      }
    }
  }

  // 3. NEXT APPEARANCES catalog table
  var headerRowIdx = -1;
  final guildColumns = <({int col, String guild})>[];
  var matColIdx = 11;

  final maxHeaderScan = lines.length < 10 ? lines.length : 10;
  for (var i = 0; i < maxHeaderScan; i++) {
    final f = parseCsvLine(lines[i]);
    final idx = f.indexWhere((val) => val.trim().toLowerCase() == 'material');
    if (idx != -1) {
      headerRowIdx = i;
      matColIdx = idx;
      for (var c = idx + 1; c < f.length; c++) {
        final gName = f[c].trim();
        if (gName.isNotEmpty) {
          guildColumns.add((col: c, guild: gName));
        }
      }
      break;
    }
  }

  if (guildColumns.isEmpty) {
    const defaultGuilds = [
      'Anguish 1.0', 'Agony', 'Despair', 'Melancholy', 'Torment',
      'Coral', 'Deepshards', 'Remembrance', 'Sparring', 'Trials',
      'Towers', 'Towers (Balor, HoA)',
    ];
    for (var idx = 0; idx < defaultGuilds.length; idx++) {
      guildColumns.add((col: 12 + idx, guild: defaultGuilds[idx]));
    }
  }

  final catalog = <MaterialSearchResult>[];
  final now = (nowOverride ?? DateTime.now()).toUtc();
  final todayMidnight = DateTime.utc(now.year, now.month, now.day);
  final startRow = headerRowIdx != -1 ? headerRowIdx + 2 : 6;

  for (var i = startRow; i < lines.length; i++) {
    final f = parseCsvLine(lines[i]);
    String mat = '';
    if (f.length > matColIdx && f[matColIdx].trim().isNotEmpty) {
      mat = f[matColIdx].trim();
    } else if (f.length > 11 && f[11].trim().isNotEmpty) {
      mat = f[11].trim();
    } else if (f.length > 10 && f[10].trim().isNotEmpty) {
      mat = f[10].trim();
    }
    if (mat.isEmpty || mat.startsWith('ALL MISSING') || mat.contains(':') || mat.length < 2) {
      continue;
    }

    final appearances = <MaterialGuildAppearance>[];
    for (final gc in guildColumns) {
      if (gc.col >= f.length) continue;
      final dateVal = f[gc.col].trim();
      if (dateVal.isNotEmpty && dateVal != '#N/A' && dateVal != 'N/A' && dateVal.length > 2) {
        int? daysUntil;
        final parsed = _parseMonthDayUtc(dateVal, now.year);
        if (parsed != null) {
          var diff = parsed.difference(todayMidnight).inDays;
          if (diff < 0) {
            final nextYear = _parseMonthDayUtc(dateVal, now.year + 1);
            if (nextYear != null) {
              diff = nextYear.difference(todayMidnight).inDays;
            }
          }
          daysUntil = diff;
        }
        appearances.add(MaterialGuildAppearance(
          guildName: gc.guild,
          nextDate: dateVal,
          daysUntil: daysUntil,
        ));
      }
    }

    if (appearances.isNotEmpty) {
      appearances.sort((a, b) => (a.daysUntil ?? 999).compareTo(b.daysUntil ?? 999));
      catalog.add(MaterialSearchResult(
        materialName: mat,
        guildAppearances: appearances,
      ));
    }
  }

  catalog.sort((a, b) => a.materialName.toLowerCase().compareTo(b.materialName.toLowerCase()));

  return ParsedForecastBundle(
    today: DayForecast(dateTitle: todayTitle, guilds: todayGuilds),
    tomorrow: DayForecast(dateTitle: tomorrowTitle, guilds: tomorrowGuilds),
    catalog: catalog,
  );
}
