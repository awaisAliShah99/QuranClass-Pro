import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/core/preferences/settings_preferences_repository.dart';
import 'package:hifaz_tracker/core/theme/app_theme_controller.dart';
import 'package:hifaz_tracker/features/settings/presentation/state/app_locale_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('uses System theme and English when no preferences are saved', () async {
    final preferences = await SharedPreferences.getInstance();
    final repository = SettingsPreferencesRepository(preferences);

    final themeController = AppThemeController(repository);
    final localeController = AppLocaleController(repository);
    await themeController.load();
    await localeController.load();

    expect(themeController.themeMode, ThemeMode.system);
    expect(localeController.locale, const Locale('en'));
  });

  test('persists and restores selected theme and locale', () async {
    final preferences = await SharedPreferences.getInstance();
    final repository = SettingsPreferencesRepository(preferences);
    final themeController = AppThemeController(repository);
    final localeController = AppLocaleController(repository);
    await themeController.load();
    await localeController.load();

    await themeController.setThemeMode(ThemeMode.dark);
    await localeController.setLocale(const Locale('ur'));

    final restoredThemeController = AppThemeController(repository);
    final restoredLocaleController = AppLocaleController(repository);
    await restoredThemeController.load();
    await restoredLocaleController.load();

    expect(restoredThemeController.themeMode, ThemeMode.dark);
    expect(restoredLocaleController.locale, const Locale('ur'));
  });

  test('rejects unsupported locales without changing the saved locale', () async {
    final preferences = await SharedPreferences.getInstance();
    final repository = SettingsPreferencesRepository(preferences);
    final controller = AppLocaleController(repository);
    await controller.load();

    await expectLater(
      controller.setLocale(const Locale('ar')),
      throwsArgumentError,
    );
    expect(controller.locale, const Locale('en'));
    expect(preferences.getString('app_locale'), isNull);
  });
}
