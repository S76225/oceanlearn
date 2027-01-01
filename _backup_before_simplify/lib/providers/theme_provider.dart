import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';

/// Persists Light/Dark theme preference and sound toggle using SharedPreferences.
class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  bool _aquariumSoundEnabled = true;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  bool get aquariumSoundEnabled => _aquariumSoundEnabled;

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(AppConstants.prefDarkMode) ?? false;
    _aquariumSoundEnabled =
        prefs.getBool(AppConstants.prefAquariumSound) ?? true;
    notifyListeners();
  }

  Future<void> toggleDarkMode([bool? value]) async {
    _isDarkMode = value ?? !_isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefDarkMode, _isDarkMode);
  }

  Future<void> toggleAquariumSound() async {
    _aquariumSoundEnabled = !_aquariumSoundEnabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefAquariumSound, _aquariumSoundEnabled);
  }
}
