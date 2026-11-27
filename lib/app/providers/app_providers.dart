import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:hifaz_tracker/core/theme/app_theme_controller.dart';
import 'package:hifaz_tracker/features/attendance/presentation/state/attendance_controller.dart';
import 'package:hifaz_tracker/features/fees/presentation/state/fee_controller.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/state/hafiz_profile_controller.dart';
import 'package:hifaz_tracker/features/reports/presentation/state/reports_controller.dart';
import 'package:hifaz_tracker/features/settings/presentation/state/app_locale_controller.dart';
import 'package:hifaz_tracker/features/students/presentation/state/student_controller.dart';

class AppProviders extends StatelessWidget {
  const AppProviders({
    required this.child,
    required this.themeController,
    required this.localeController,
    required this.profileController,
    required this.studentController,
    required this.attendanceController,
    required this.feeController,
    required this.reportsController,
    super.key,
  });

  final Widget child;
  final AppThemeController themeController;
  final AppLocaleController localeController;
  final HafizProfileController profileController;
  final StudentController studentController;
  final AttendanceController attendanceController;
  final FeeController feeController;
  final ReportsController reportsController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeController),
        ChangeNotifierProvider.value(value: localeController),
        ChangeNotifierProvider.value(value: profileController),
        ChangeNotifierProvider.value(value: studentController),
        ChangeNotifierProvider.value(value: attendanceController),
        ChangeNotifierProvider.value(value: feeController),
        ChangeNotifierProvider.value(value: reportsController),
      ],
      child: child,
    );
  }
}
