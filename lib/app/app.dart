import 'package:flutter/material.dart';

import 'package:hifaz_tracker/app/navigation/app_shell.dart';
import 'package:hifaz_tracker/app/providers/app_providers.dart';
import 'package:hifaz_tracker/core/theme/app_theme.dart';
import 'package:hifaz_tracker/core/theme/app_theme_controller.dart';
import 'package:hifaz_tracker/features/attendance/presentation/state/attendance_controller.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/onboarding_screen.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/state/hafiz_profile_controller.dart';
import 'package:hifaz_tracker/features/students/presentation/state/student_controller.dart';
import 'package:provider/provider.dart';

class HifazTrackerApp extends StatelessWidget {
  const HifazTrackerApp({
    required this.profileController,
    required this.studentController,
    required this.attendanceController,
    super.key,
  });

  final HafizProfileController profileController;
  final StudentController studentController;
  final AttendanceController attendanceController;

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      profileController: profileController,
      studentController: studentController,
      attendanceController: attendanceController,
      child: Consumer<AppThemeController>(
        builder: (context, themeController, child) {
          return Consumer<HafizProfileController>(
            builder: (context, profile, child) {
              return MaterialApp(
                title: 'Hifaz Tracker',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: themeController.themeMode,
                home: profile.hasName
                    ? const AppShell()
                    : const OnboardingScreen(),
              );
            },
          );
        },
      ),
    );
  }
}
