import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:hifaz_tracker/core/theme/app_theme_controller.dart';
import 'package:hifaz_tracker/features/attendance/presentation/state/attendance_controller.dart';
import 'package:hifaz_tracker/features/fees/presentation/state/fee_controller.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/state/hafiz_profile_controller.dart';
import 'package:hifaz_tracker/features/reports/presentation/state/reports_controller.dart';
import 'package:hifaz_tracker/features/settings/presentation/state/app_locale_controller.dart';
import 'package:hifaz_tracker/features/students/presentation/state/student_controller.dart';

class AppProviders extends StatefulWidget {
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
  State<AppProviders> createState() => _AppProvidersState();
}

class _AppProvidersState extends State<AppProviders> {
  StudentController? _studentController;
  Set<int> _knownStudentIds = const {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = widget.studentController;
    if (identical(controller, _studentController)) {
      return;
    }
    _studentController?.removeListener(_handleStudentChanges);
    _studentController = controller;
    _knownStudentIds = {for (final student in controller.students) student.id};
    controller.addListener(_handleStudentChanges);
  }

  @override
  void dispose() {
    _studentController?.removeListener(_handleStudentChanges);
    super.dispose();
  }

  void _handleStudentChanges() {
    final controller = _studentController;
    if (controller == null) {
      return;
    }

    final currentIds = {for (final student in controller.students) student.id};
    final deletedIds = _knownStudentIds.difference(currentIds);
    _knownStudentIds = currentIds;
    for (final id in deletedIds) {
      widget.attendanceController.removeStudentCache(id);
      widget.feeController.removeStudentCache(id);
      widget.reportsController.removeStudentCache(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.themeController),
        ChangeNotifierProvider.value(value: widget.localeController),
        ChangeNotifierProvider.value(value: widget.profileController),
        ChangeNotifierProvider.value(value: widget.studentController),
        ChangeNotifierProvider.value(value: widget.attendanceController),
        ChangeNotifierProvider.value(value: widget.feeController),
        ChangeNotifierProvider.value(value: widget.reportsController),
      ],
      child: widget.child,
    );
  }
}
