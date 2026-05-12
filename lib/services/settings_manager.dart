import 'package:flutter/material.dart';
import 'settings_service.dart';

class SettingsManager extends ChangeNotifier {
  final SettingsService _service = SettingsService();
  bool _isDarkMode = true;
  bool _isCelsius = true;

  bool get isDarkMode => _isDarkMode;
  bool get isCelsius => _isCelsius;

  SettingsManager() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _isDarkMode = await _service.isDarkMode();
    _isCelsius = await _service.isCelsius();
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    await _service.setDarkMode(_isDarkMode);
    notifyListeners();
  }

  Future<void> toggleUnit() async {
    _isCelsius = !_isCelsius;
    await _service.setCelsius(_isCelsius);
    notifyListeners();
  }
}