class Country {
  final String cca3;
  final String commonName;
  final String officialName;
  final String capital;
  final String region;
  final String subregion;
  final int population;
  final double area;
  final String flagUrl;
  final List<String> languages;
  final List<String> currencies;
  final List<String> borders;
  final List<String> timezones;
  bool isFavorite;

  Country({
    required this.cca3,
    required this.commonName,
    required this.officialName,
    required this.capital,
    required this.region,
    required this.subregion,
    required this.population,
    required this.area,
    required this.flagUrl,
    required this.languages,
    required this.currencies,
    required this.borders,
    required this.timezones,
    this.isFavorite = false,
  });

  // ─── API JSON → Country ───────────────────
  factory Country.fromJson(Map<String, dynamic> json) {
    // Nom
    final name = json['name'] as Map<String, dynamic>? ?? {};
    final commonName   = name['common']   as String? ?? 'Inconnu';
    final officialName = name['official'] as String? ?? 'Inconnu';

    // Capitale
    final capitalList = json['capital'] as List<dynamic>?;
    final capital = capitalList != null && capitalList.isNotEmpty
        ? capitalList[0] as String
        : 'N/A';

    // Langues
    final langsMap = json['languages'] as Map<String, dynamic>? ?? {};
    final languages = langsMap.values.map((e) => e.toString()).toList();

    // Monnaies
    final currMap = json['currencies'] as Map<String, dynamic>? ?? {};
    final currencies = currMap.values
        .map((e) => (e as Map<String, dynamic>)['name']?.toString() ?? '')
        .toList();

    // Voisins
    final bordersList = json['borders'] as List<dynamic>? ?? [];
    final borders = bordersList.map((e) => e.toString()).toList();

    // Timezones
    final tzList = json['timezones'] as List<dynamic>? ?? [];
    final timezones = tzList.map((e) => e.toString()).toList();

    // Flag
    final flags = json['flags'] as Map<String, dynamic>? ?? {};
    final flagUrl = flags['png'] as String? ?? '';

    return Country(
      cca3:         json['cca3'] as String? ?? '',
      commonName:   commonName,
      officialName: officialName,
      capital:      capital,
      region:       json['region']    as String? ?? 'N/A',
      subregion:    json['subregion'] as String? ?? 'N/A',
      population:   json['population'] as int? ?? 0,
      area:         (json['area'] as num?)?.toDouble() ?? 0.0,
      flagUrl:      flagUrl,
      languages:    languages,
      currencies:   currencies,
      borders:      borders,
      timezones:    timezones,
    );
  }

  // ─── Country → SQLite Map ─────────────────
  Map<String, dynamic> toMap() => {
    'cca3':         cca3,
    'commonName':   commonName,
    'officialName': officialName,
    'capital':      capital,
    'region':       region,
    'subregion':    subregion,
    'population':   population,
    'area':         area,
    'flagUrl':      flagUrl,
    'languages':    languages.join('|'),
    'currencies':   currencies.join('|'),
    'borders':      borders.join('|'),
    'timezones':    timezones.join('|'),
    'isFavorite':   isFavorite ? 1 : 0,
  };

  // ─── SQLite Map → Country ─────────────────
  factory Country.fromMap(Map<String, dynamic> map) => Country(
    cca3:         map['cca3'] as String,
    commonName:   map['commonName'] as String,
    officialName: map['officialName'] as String,
    capital:      map['capital'] as String,
    region:       map['region'] as String,
    subregion:    map['subregion'] as String,
    population:   map['population'] as int,
    area:         map['area'] as double,
    flagUrl:      map['flagUrl'] as String,
    languages:    (map['languages'] as String).split('|'),
    currencies:   (map['currencies'] as String).split('|'),
    borders:      (map['borders'] as String).split('|'),
    timezones:    (map['timezones'] as String).split('|'),
    isFavorite:   (map['isFavorite'] as int) == 1,
  );

  // formatage population 
  String get formattedPopulation {
    if (population >= 1000000000) {
      return '${(population / 1000000000).toStringAsFixed(1)}B';
    } else if (population >= 1000000) {
      return '${(population / 1000000).toStringAsFixed(1)}M';
    } else if (population >= 1000) {
      return '${(population / 1000).toStringAsFixed(1)}K';
    }
    return population.toString();
  }

  // formatage superficie
  String get formattedArea {
    if (area >= 1000000) {
      return '${(area / 1000000).toStringAsFixed(2)}M km²';
    } else if (area >= 1000) {
      return '${(area / 1000).toStringAsFixed(1)}K km²';
    }
    return '${area.toStringAsFixed(0)} km²';
  }
}