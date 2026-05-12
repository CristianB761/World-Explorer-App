import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyCelsius = 'celsius';

  Future<bool> isDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? true;
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, value);
  }

  Future<bool> isCelsius() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyCelsius) ?? true;
  }

  Future<void> setCelsius(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyCelsius, value);
  }
}