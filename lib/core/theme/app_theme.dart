import 'package:flutter/material.dart';

import 'package:hifaz_tracker/core/theme/app_colors.dart';

abstract final class AppTheme {
  static const TextTheme _textTheme = TextTheme(
    headlineSmall: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    ),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontSize: 16, height: 1.5),
    bodyMedium: TextStyle(fontSize: 14, height: 1.5),
  );

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.emerald700,
      onPrimary: AppColors.white,
      secondary: AppColors.emerald600,
      onSecondary: AppColors.white,
      error: AppColors.red700,
      onError: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.navy900,
      outline: AppColors.slate200,
      surfaceContainerHighest: AppColors.slate200,
    ),
    scaffoldBackgroundColor: AppColors.lightBackground,
    textTheme: _textTheme.apply(
      bodyColor: AppColors.navy900,
      displayColor: AppColors.navy900,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.lightBackground,
      foregroundColor: AppColors.navy900,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: AppColors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.slate200),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.white,
      indicatorColor: Color(0xFFD1FAE5),
    ),
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.emerald400,
      onPrimary: AppColors.navy900,
      secondary: AppColors.emerald500,
      onSecondary: AppColors.navy900,
      error: AppColors.red300,
      onError: AppColors.navy900,
      surface: AppColors.navy800,
      onSurface: AppColors.slate200,
      outline: AppColors.navy700,
      surfaceContainerHighest: AppColors.navy700,
    ),
    scaffoldBackgroundColor: AppColors.navy900,
    textTheme: _textTheme.apply(
      bodyColor: AppColors.slate200,
      displayColor: AppColors.slate200,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy900,
      foregroundColor: AppColors.slate200,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: AppColors.navy800,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.navy700),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.navy800,
      indicatorColor: Color(0xFF064E3B),
    ),
  );
}
