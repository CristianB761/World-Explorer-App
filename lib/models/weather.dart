class Weather {
  final double temperature;
  final double windSpeed;
  final int weatherCode;
  final String time;

  const Weather({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.time,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'] as Map<String, dynamic>?;
    if (current == null) {
      throw const FormatException('No se encontró current_weather');
    }
    return Weather(
      temperature: (current['temperature'] as num).toDouble(),
      windSpeed: (current['windspeed'] as num).toDouble(),
      weatherCode: (current['weathercode'] as num).toInt(),
      time: current['time']?.toString() ?? 'Hora no disponible',
    );
  }

  String get conditionDescription {
    switch (weatherCode) {
      case 0:
        return 'Despejado';
      case 1:
      case 2:
      case 3:
        return 'Parcialmente nublado';
      case 45:
      case 48:
        return 'Niebla';
      case 51:
      case 53:
      case 55:
        return 'Llovizna';
      case 61:
      case 63:
      case 65:
        return 'Lluvia';
      case 71:
      case 73:
      case 75:
        return 'Nieve';
      case 80:
      case 81:
      case 82:
        return 'Chubascos';
      case 95:
      case 96:
      case 99:
        return 'Tormenta';
      default:
        return 'Condición variable';
    }
  }
}

class DailyForecast {
  final String date;
  final double maxTemp;
  final double minTemp;
  final int weatherCode;

  const DailyForecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json, int index) {
    final dates = json['daily']['time'] as List<dynamic>;
    final maxTemps = json['daily']['temperature_2m_max'] as List<dynamic>;
    final minTemps = json['daily']['temperature_2m_min'] as List<dynamic>;
    final codes = json['daily']['weathercode'] as List<dynamic>;

    return DailyForecast(
      date: dates[index].toString(),
      maxTemp: (maxTemps[index] as num).toDouble(),
      minTemp: (minTemps[index] as num).toDouble(),
      weatherCode: (codes[index] as num).toInt(),
    );
  }

  String get conditionDescription {
    switch (weatherCode) {
      case 0:
        return '☀️';
      case 1:
      case 2:
      case 3:
        return '⛅';
      case 45:
      case 48:
        return '🌫️';
      case 51:
      case 53:
      case 55:
        return '🌧️';
      case 61:
      case 63:
      case 65:
        return '🌧️';
      case 71:
      case 73:
      case 75:
        return '❄️';
      case 80:
      case 81:
      case 82:
        return '🌦️';
      case 95:
      case 96:
      case 99:
        return '⛈️';
      default:
        return '🌥️';
    }
  }
}