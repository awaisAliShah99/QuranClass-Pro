import 'package:flutter/material.dart';

import 'package:hifaz_tracker/app/navigation/app_shell.dart';
import 'package:hifaz_tracker/app/providers/app_providers.dart';
import 'package:hifaz_tracker/core/theme/app_theme.dart';
import 'package:hifaz_tracker/core/theme/app_theme_controller.dart';
import 'package:provider/provider.dart';

class HifazTrackerApp extends StatelessWidget {
  const HifazTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      child: Consumer<AppThemeController>(
        builder: (context, themeController, child) {
          return MaterialApp(
            title: 'Hifaz Tracker',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeController.themeMode,
            home: const AppShell(),
          );
        },
      ),
    );
  }
}
