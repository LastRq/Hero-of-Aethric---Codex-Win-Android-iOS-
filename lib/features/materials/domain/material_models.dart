class GuildStock {
  const GuildStock({
    required this.guildName,
    required this.materials,
  });

  final String guildName;
  final List<String> materials;

  Map<String, dynamic> toJson() => {
        'guildName': guildName,
        'materials': materials,
      };

  factory GuildStock.fromJson(Map<String, dynamic> json) => GuildStock(
        guildName: json['guildName'] as String? ?? '',
        materials: (json['materials'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
      );
}

class DayForecast {
  const DayForecast({
    required this.dateTitle,
    required this.guilds,
  });

  final String dateTitle;
  final List<GuildStock> guilds;

  Map<String, dynamic> toJson() => {
        'dateTitle': dateTitle,
        'guilds': guilds.map((g) => g.toJson()).toList(),
      };

  factory DayForecast.fromJson(Map<String, dynamic> json) => DayForecast(
        dateTitle: json['dateTitle'] as String? ?? '',
        guilds: (json['guilds'] as List<dynamic>? ?? const [])
            .map((e) => GuildStock.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class MaterialGuildAppearance {
  const MaterialGuildAppearance({
    required this.guildName,
    required this.nextDate,
    this.daysUntil,
  });

  final String guildName;
  final String nextDate;
  final int? daysUntil;

  Map<String, dynamic> toJson() => {
        'guildName': guildName,
        'nextDate': nextDate,
        'daysUntil': daysUntil,
      };

  factory MaterialGuildAppearance.fromJson(Map<String, dynamic> json) =>
      MaterialGuildAppearance(
        guildName: json['guildName'] as String? ?? '',
        nextDate: json['nextDate'] as String? ?? '',
        daysUntil: json['daysUntil'] as int?,
      );
}

class MaterialSearchResult {
  const MaterialSearchResult({
    required this.materialName,
    required this.guildAppearances,
  });

  final String materialName;
  final List<MaterialGuildAppearance> guildAppearances;

  Map<String, dynamic> toJson() => {
        'materialName': materialName,
        'guildAppearances': guildAppearances.map((a) => a.toJson()).toList(),
      };

  factory MaterialSearchResult.fromJson(Map<String, dynamic> json) =>
      MaterialSearchResult(
        materialName: json['materialName'] as String? ?? '',
        guildAppearances: (json['guildAppearances'] as List<dynamic>? ?? const [])
            .map((e) => MaterialGuildAppearance.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ParsedForecastBundle {
  const ParsedForecastBundle({
    required this.today,
    required this.tomorrow,
    required this.catalog,
  });

  final DayForecast today;
  final DayForecast tomorrow;
  final List<MaterialSearchResult> catalog;
}
