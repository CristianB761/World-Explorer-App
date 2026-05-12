import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  Future<Weather> getCurrentWeather({
    required double latitude,
    required double longitude,
  }) async {
    final url = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': latitude.toStringAsFixed(4),
        'longitude': longitude.toStringAsFixed(4),
        'current_weather': 'true',
      },
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('Error al obtener el clima. Código: ${response.statusCode}');
      }

      dynamic decoded;
      try {
        decoded = json.decode(response.body);
      } catch (e) {
        throw Exception('El servidor del clima devolvió un formato inválido.');
      }

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Formato de respuesta del clima inesperado.');
      }
      return Weather.fromJson(decoded);
    } on SocketException {
      throw Exception('Sin conexión a Internet. No se pudo obtener el clima.');
    } on TimeoutException {
      throw Exception('El clima no se pudo cargar por tiempo de espera agotado.');
    } catch (e) {
      throw Exception('Error al obtener el clima: ${e.toString()}');
    }
  }

  Future<List<DailyForecast>> getDailyForecast({
    required double latitude,
    required double longitude,
  }) async {
    final url = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': latitude.toStringAsFixed(4),
        'longitude': longitude.toStringAsFixed(4),
        'daily': 'temperature_2m_max,temperature_2m_min,weathercode',
        'timezone': 'auto',
      },
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('Error al obtener previsión. Código: ${response.statusCode}');
      }

      dynamic decoded;
      try {
        decoded = json.decode(response.body);
      } catch (e) {
        throw Exception('La previsión devolvió un formato inválido.');
      }

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Formato de previsión inesperado.');
      }
      final List<dynamic> dates = decoded['daily']['time'];
      final List<DailyForecast> forecast = [];
      for (int i = 0; i < dates.length; i++) {
        forecast.add(DailyForecast.fromJson(decoded, i));
      }
      return forecast;
    } on SocketException {
      throw Exception('Sin conexión a Internet. No se pudo cargar la previsión.');
    } on TimeoutException {
      throw Exception('La previsión no se cargó por tiempo de espera agotado.');
    } catch (e) {
      throw Exception('Error al obtener previsión: ${e.toString()}');
    }
  }
}