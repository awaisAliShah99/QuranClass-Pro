import 'package:flutter/material.dart';

import 'package:hifaz_tracker/core/preferences/settings_preferences_repository.dart';

class AppThemeController extends ChangeNotifier {
  AppThemeController(this._repository);

  final SettingsPreferencesRepository _repository;
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    _themeMode = _repository.loadThemeMode();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    if (_themeMode == themeMode) {
      return;
    }

    final previousMode = _themeMode;
    _themeMode = themeMode;
    notifyListeners();
    try {
      await _repository.saveThemeMode(themeMode);
    } catch (_) {
      _themeMode = previousMode;
      notifyListeners();
      rethrow;
    }
  }
}
