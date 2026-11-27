import 'package:flutter/widgets.dart';

import 'package:hifaz_tracker/core/preferences/settings_preferences_repository.dart';

class AppLocaleController extends ChangeNotifier {
  AppLocaleController(this._repository);

  final SettingsPreferencesRepository _repository;
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  Future<void> load() async {
    _locale = _repository.loadLocale();
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode != 'en' && locale.languageCode != 'ur') {
      throw ArgumentError.value(locale, 'locale', 'Unsupported language.');
    }
    if (_locale == locale) {
      return;
    }

    final previousLocale = _locale;
    _locale = locale;
    notifyListeners();
    try {
      await _repository.saveLocale(locale);
    } catch (_) {
      _locale = previousLocale;
      notifyListeners();
      rethrow;
    }
  }
}
