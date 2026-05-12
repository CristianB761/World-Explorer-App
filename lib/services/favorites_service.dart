import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const String _key = 'favorites';

  Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  Future<void> addFavorite(String countryName) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getFavorites();
    if (!list.contains(countryName)) {
      list.add(countryName);
      await prefs.setStringList(_key, list);
    }
  }

  Future<void> removeFavorite(String countryName) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getFavorites();
    if (list.contains(countryName)) {
      list.remove(countryName);
      await prefs.setStringList(_key, list);
    }
  }

  Future<bool> isFavorite(String countryName) async {
    final list = await getFavorites();
    return list.contains(countryName);
  }
}