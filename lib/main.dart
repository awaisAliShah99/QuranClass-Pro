import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/database/app_database.dart';
import 'core/preferences/settings_preferences_repository.dart';
import 'core/theme/app_theme_controller.dart';
import 'features/attendance/data/attendance_repository.dart';
import 'features/attendance/presentation/state/attendance_controller.dart';
import 'features/fees/data/fee_repository.dart';
import 'features/fees/presentation/state/fee_controller.dart';
import 'features/onboarding/data/hafiz_profile_repository.dart';
import 'features/onboarding/presentation/state/hafiz_profile_controller.dart';
import 'features/reports/data/reports_repository.dart';
import 'features/reports/presentation/state/reports_controller.dart';
import 'features/settings/presentation/state/app_locale_controller.dart';
import 'features/students/data/student_repository.dart';
import 'features/students/presentation/state/student_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final settingsRepository = SettingsPreferencesRepository(preferences);
  final themeController = AppThemeController(settingsRepository);
  await themeController.load();
  final localeController = AppLocaleController(settingsRepository);
  await localeController.load();
  final profileController = HafizProfileController(
    HafizProfileRepository(preferences),
  );
  await profileController.load();

  final database = await AppDatabase.open();
  final studentController = StudentController(StudentRepository(database));
  await studentController.load();
  final attendanceController = AttendanceController(
    AttendanceRepository(database),
  );
  final feeController = FeeController(FeeRepository(database));
  final reportsController = ReportsController(
    ReportsRepository(
      students: StudentRepository(database),
      attendance: AttendanceRepository(database),
      fees: FeeRepository(database),
    ),
  );

  runApp(
    HifazTrackerApp(
      themeController: themeController,
      localeController: localeController,
      profileController: profileController,
      studentController: studentController,
      attendanceController: attendanceController,
      feeController: feeController,
      reportsController: reportsController,
    ),
  );
}
