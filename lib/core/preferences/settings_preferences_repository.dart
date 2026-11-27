import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPreferencesRepository {
  const SettingsPreferencesRepository(this._preferences);

  static const _themeModeKey = 'theme_mode';
  static const _localeKey = 'app_locale';

  final SharedPreferences _preferences;

  ThemeMode loadThemeMode() {
    final value = _preferences.getString(_themeModeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }

  Locale loadLocale() {
    final languageCode = _preferences.getString(_localeKey);
    return languageCode == 'ur'
        ? const Locale('ur')
        : const Locale('en');
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final saved = await _preferences.setString(_themeModeKey, mode.name);
    if (!saved) {
      throw StateError('Could not save the theme preference.');
    }
  }

  Future<void> saveLocale(Locale locale) async {
    final saved = await _preferences.setString(
      _localeKey,
      locale.languageCode,
    );
    if (!saved) {
      throw StateError('Could not save the language preference.');
    }
  }
}
