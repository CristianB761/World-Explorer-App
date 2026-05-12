import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/country.dart';

class CountriesService {
  Future<Country> searchCountryByName(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      throw Exception('Por favor escribe un nombre de país.');
    }

    final url = Uri.https(
      'restcountries.com',
      '/v3.1/name/$trimmed',
      {'fullText': 'false'},
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 404) {
        throw Exception('No se encontró el país "$trimmed". Verifica el nombre en inglés.');
      }
      if (response.statusCode != 200) {
        throw Exception('Error del servidor (${response.statusCode}). Intenta más tarde.');
      }

      dynamic decoded;
      try {
        decoded = json.decode(response.body);
      } catch (e) {
        throw Exception('El servidor devolvió un formato inválido.');
      }

      if (decoded is! List || decoded.isEmpty) {
        throw Exception('Formato de respuesta inesperado.');
      }
      final countryJson = decoded[0] as Map<String, dynamic>;
      return Country.fromJson(countryJson);
    } on SocketException {
      throw Exception('Sin conexión a Internet. Verifica tu red y reintenta.');
    } on TimeoutException {
      throw Exception('La petición ha tardado demasiado. Reintenta más tarde.');
    } catch (e) {
      throw Exception('Error inesperado: ${e.toString()}');
    }
  }
}