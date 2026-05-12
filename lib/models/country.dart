class Country {
  final String commonName;
  final String officialName;
  final String capital;
  final String region;
  final String subregion;
  final int population;
  final String flagPngUrl;
  final double latitude;
  final double longitude;
  final Map<String, String> languages;
  final Map<String, dynamic> currencies;
  final List<String> timezones;
  final List<String> borders;
  final double area;

  const Country({
    required this.commonName,
    required this.officialName,
    required this.capital,
    required this.region,
    required this.subregion,
    required this.population,
    required this.flagPngUrl,
    required this.latitude,
    required this.longitude,
    required this.languages,
    required this.currencies,
    required this.timezones,
    required this.borders,
    required this.area,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final nameMap = json['name'] as Map<String, dynamic>? ?? {};
    final common = nameMap['common']?.toString() ?? 'Sin nombre';
    final official = nameMap['official']?.toString() ?? 'Sin nombre oficial';

    final capitalList = json['capital'] as List<dynamic>?;
    final capital = (capitalList != null && capitalList.isNotEmpty)
        ? capitalList[0].toString()
        : 'Capital no disponible';

    final region = json['region']?.toString() ?? 'Región no disponible';
    final subregion = json['subregion']?.toString() ?? 'Subregión no disponible';
    final population = (json['population'] as num?)?.toInt() ?? 0;

    final flags = json['flags'] as Map<String, dynamic>? ?? {};
    final flagPngUrl = flags['png']?.toString() ?? '';

    double lat = 0.0, lng = 0.0;
    final capitalInfo = json['capitalInfo'] as Map<String, dynamic>?;
    if (capitalInfo != null) {
      final latlng = capitalInfo['latlng'] as List<dynamic>?;
      if (latlng != null && latlng.length >= 2) {
        lat = (latlng[0] as num).toDouble();
        lng = (latlng[1] as num).toDouble();
      }
    }
    if (lat == 0 && lng == 0) {
      final countryLatLng = json['latlng'] as List<dynamic>?;
      if (countryLatLng != null && countryLatLng.length >= 2) {
        lat = (countryLatLng[0] as num).toDouble();
        lng = (countryLatLng[1] as num).toDouble();
      }
    }

    final languagesMap = <String, String>{};
    final langs = json['languages'] as Map<String, dynamic>?;
    if (langs != null) {
      langs.forEach((key, value) {
        languagesMap[key] = value.toString();
      });
    }

    final currenciesMap = <String, dynamic>{};
    final currs = json['currencies'] as Map<String, dynamic>?;
    if (currs != null) {
      currs.forEach((key, value) {
        currenciesMap[key] = value;
      });
    }

    final timezonesList = <String>[];
    final tzs = json['timezones'] as List<dynamic>?;
    if (tzs != null) {
      timezonesList.addAll(tzs.map((e) => e.toString()));
    }

    final bordersList = <String>[];
    final brd = json['borders'] as List<dynamic>?;
    if (brd != null) {
      bordersList.addAll(brd.map((e) => e.toString()));
    }

    final areaValue = (json['area'] as num?)?.toDouble() ?? 0.0;

    return Country(
      commonName: common,
      officialName: official,
      capital: capital,
      region: region,
      subregion: subregion,
      population: population,
      flagPngUrl: flagPngUrl,
      latitude: lat,
      longitude: lng,
      languages: languagesMap,
      currencies: currenciesMap,
      timezones: timezonesList,
      borders: bordersList,
      area: areaValue,
    );
  }

  String get formattedPopulation {
    final raw = population.toString();
    return raw.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
  }

  String get formattedArea {
    if (area == 0) return 'No disponible';
    return '${area.toStringAsFixed(0)} km²';
  }

  String get formattedDensity {
    if (area == 0) return 'No disponible';
    final density = population / area;
    return '${density.toStringAsFixed(1)} hab/km²';
  }

  String get formattedLanguages {
    if (languages.isEmpty) return 'No disponible';
    return languages.values.join(', ');
  }

  String get formattedCurrencies {
    if (currencies.isEmpty) return 'No disponible';
    final names = currencies.values.map((e) {
      if (e is Map<String, dynamic>) {
        return e['name']?.toString() ?? '';
      }
      return e.toString();
    }).where((name) => name.isNotEmpty);
    return names.join(', ');
  }

  String get formattedTimezones {
    if (timezones.isEmpty) return 'No disponible';
    return timezones.join(', ');
  }

  String get formattedBorders {
    if (borders.isEmpty) return 'No disponible';
    return borders.join(', ');
  }
}