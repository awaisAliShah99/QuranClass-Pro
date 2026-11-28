import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hifaz_tracker/app/app.dart';
import 'package:hifaz_tracker/app/navigation/app_shell.dart';
import 'package:hifaz_tracker/core/preferences/settings_preferences_repository.dart';
import 'package:hifaz_tracker/core/theme/app_theme_controller.dart';
import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/attendance/presentation/state/attendance_controller.dart';
import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';
import 'package:hifaz_tracker/features/fees/presentation/state/fee_controller.dart';
import 'package:hifaz_tracker/features/onboarding/data/hafiz_profile_repository.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/state/hafiz_profile_controller.dart';
import 'package:hifaz_tracker/features/reports/presentation/state/reports_controller.dart';
import 'package:hifaz_tracker/features/reports/domain/report_models.dart';
import 'package:hifaz_tracker/features/reports/presentation/widgets/report_charts.dart';
import 'package:hifaz_tracker/features/settings/presentation/state/app_locale_controller.dart';
import 'package:hifaz_tracker/features/students/domain/student.dart';
import 'package:hifaz_tracker/features/students/presentation/state/student_controller.dart';
import 'package:hifaz_tracker/features/students/presentation/widgets/student_form_dialog.dart';
import 'package:hifaz_tracker/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<HifazTrackerApp> _createApp({
  String? initialName,
  StudentController? studentController,
  AttendanceController? attendanceController,
  FeeController? feeController,
  ReportsController? reportsController,
}) async {
  SharedPreferences.setMockInitialValues(
    initialName == null ? {} : {'hafiz_name': initialName},
  );
  final preferences = await SharedPreferences.getInstance();
  final settingsRepository = SettingsPreferencesRepository(preferences);
  final themeController = AppThemeController(settingsRepository);
  await themeController.load();
  final localeController = AppLocaleController(settingsRepository);
  await localeController.load();
  final controller = HafizProfileController(
    HafizProfileRepository(preferences),
  );
  await controller.load();
  final selectedStudentController =
      studentController ?? StudentController.empty();
  return HifazTrackerApp(
    themeController: themeController,
    localeController: localeController,
    profileController: controller,
    studentController: selectedStudentController,
    attendanceController: attendanceController ?? AttendanceController.empty(),
    feeController: feeController ?? FeeController.empty(),
    reportsController: reportsController ?? ReportsController.empty(),
  );
}

Future<HifazTrackerApp> _createAppFromProfile(
  HafizProfileController profileController,
) async {
  final preferences = await SharedPreferences.getInstance();
  final settingsRepository = SettingsPreferencesRepository(preferences);
  final themeController = AppThemeController(settingsRepository);
  await themeController.load();
  final localeController = AppLocaleController(settingsRepository);
  await localeController.load();
  final studentController = StudentController.empty();
  return HifazTrackerApp(
    themeController: themeController,
    localeController: localeController,
    profileController: profileController,
    studentController: studentController,
    attendanceController: AttendanceController.empty(),
    feeController: FeeController.empty(),
    reportsController: ReportsController.empty(),
  );
}

class _HomeStudentController extends StudentController {
  _HomeStudentController(List<Student> students)
    : _students = List.of(students),
      super.empty();

  final List<Student> _students;

  @override
  List<Student> get students => List.unmodifiable(_students);

  @override
  bool get isLoading => false;

  @override
  String? get errorMessage => null;

  void removeStudent(int id) {
    _students.removeWhere((student) => student.id == id);
    notifyListeners();
  }

  @override
  Future<bool> deleteStudent(int id) async {
    removeStudent(id);
    return true;
  }
}

void main() {
  testWidgets('Home shows and refreshes today attendance counts', (
    tester,
  ) async {
    final createdAt = DateTime(2026);
    final students = _HomeStudentController([
      for (final entry in [
        (id: 1, name: 'Present'),
        (id: 2, name: 'Absent'),
        (id: 3, name: 'Leave'),
        (id: 4, name: 'Unmarked'),
      ])
        Student(
          id: entry.id,
          name: entry.name,
          createdAt: createdAt,
          updatedAt: createdAt,
        ),
    ]);
    final attendance = AttendanceController.empty();
    final today = dateOnly(DateTime.now());
    await attendance.selectDate(today);
    await attendance.saveStatus(
      students.students[0].id,
      AttendanceStatus.present,
    );
    await attendance.saveStatus(
      students.students[1].id,
      AttendanceStatus.absent,
    );
    await attendance.saveStatus(
      students.students[2].id,
      AttendanceStatus.leave,
    );
    expect(attendance.todayStatuses?.values.toSet(), {
      AttendanceStatus.present,
      AttendanceStatus.absent,
      AttendanceStatus.leave,
    });

    await tester.pumpWidget(
      await _createApp(
        initialName: 'Hafiz',
        studentController: students,
        attendanceController: attendance,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text("Today's Attendance Summary"), findsOneWidget);
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('todayAttendancePresentCount')),
          )
          .data,
      '1',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('todayAttendanceAbsentCount')),
          )
          .data,
      '1',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('todayAttendanceLeaveCount')))
          .data,
      '1',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('todayAttendanceTotalStudents')),
          )
          .data,
      '4',
    );

    expect(
      await attendance.saveStatus(
        students.students[0].id,
        AttendanceStatus.absent,
      ),
      isTrue,
    );
    expect(
      attendance.todayStatuses?[students.students[0].id],
      AttendanceStatus.absent,
    );
    expect(
      attendance.todayStatuses!.values
          .where((status) => status == AttendanceStatus.absent)
          .length,
      2,
    );
    await tester.pump();
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('todayAttendancePresentCount')),
          )
          .data,
      '0',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('todayAttendanceAbsentCount')),
          )
          .data,
      '2',
    );

    await attendance.selectDate(today.subtract(const Duration(days: 1)));
    await attendance.saveStatus(
      students.students[3].id,
      AttendanceStatus.present,
    );
    students.removeStudent(students.students[3].id);
    await tester.pump();
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('todayAttendancePresentCount')),
          )
          .data,
      '0',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('todayAttendanceAbsentCount')),
          )
          .data,
      '2',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('todayAttendanceTotalStudents')),
          )
          .data,
      '3',
    );
  });

  testWidgets('shows all primary navigation destinations', (tester) async {
    await tester.pumpWidget(await _createApp(initialName: 'Hafiz'));

    final welcome = find.text('Welcome, Hafiz');
    expect(welcome, findsOneWidget);
    expect(tester.getTopLeft(welcome).dx, 24);
    expect(tester.getTopLeft(welcome).dy, lessThan(80));
    expect(
      find.text('Your student and attendance overview will appear here.'),
      findsNothing,
    );

    final navigationBar = find.byType(NavigationBar);
    for (final destination in [
      'Home',
      'Attendance',
      'Fees',
      'Reports',
      'Settings',
    ]) {
      expect(
        find.descendant(of: navigationBar, matching: find.text(destination)),
        findsOneWidget,
      );
    }
  });

  testWidgets('changes screens and supports all theme modes', (tester) async {
    await tester.pumpWidget(await _createApp(initialName: 'Hafiz'));

    final navigationBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: navigationBar, matching: find.text('Attendance')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('attendanceScreenTitle')), findsOneWidget);

    await tester.tap(
      find.descendant(of: navigationBar, matching: find.text('Settings')),
    );
    await tester.pumpAndSettle();

    for (final mode in [ThemeMode.dark, ThemeMode.light, ThemeMode.system]) {
      final label = switch (mode) {
        ThemeMode.dark => 'Dark',
        ThemeMode.light => 'Light',
        ThemeMode.system => 'System',
      };
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        mode,
      );
    }
  });

  testWidgets('settings updates language throughout the app and enables RTL', (
    tester,
  ) async {
    await tester.pumpWidget(await _createApp(initialName: 'Hafiz'));

    final navigationBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: navigationBar, matching: find.text('Settings')),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Urdu'));
    await tester.tap(find.text('Urdu'));
    await tester.pumpAndSettle();

    expect(find.text('ترتیبات'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.byType(AppShell))),
      TextDirection.rtl,
    );

    final urduNavigationBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: urduNavigationBar, matching: find.text('ہوم')),
    );
    await tester.pumpAndSettle();
    expect(find.text('خوش آمدید، Hafiz'), findsOneWidget);
    expect(find.text('طالب علم شامل کریں'), findsWidgets);
    expect(find.text('آج کی حاضری کا خلاصہ'), findsOneWidget);
  });

  testWidgets('settings theme selection immediately applies app theme', (
    tester,
  ) async {
    await tester.pumpWidget(await _createApp(initialName: 'Hafiz'));
    final navigationBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: navigationBar, matching: find.text('Settings')),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Dark'));
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(
      Theme.of(tester.element(find.byType(AppShell))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('attendance marks students and displays their history', (
    tester,
  ) async {
    final students = StudentController.empty();
    await students.addStudent('Ali');
    final attendance = AttendanceController.empty();
    final today = dateOnly(DateTime.now());
    final previousDate = today.subtract(const Duration(days: 1));
    await attendance.selectDate(previousDate);
    await attendance.saveStatus(
      students.students.single.id,
      AttendanceStatus.leave,
    );
    await attendance.selectDate(today);
    await tester.pumpWidget(
      await _createApp(
        initialName: 'Hafiz',
        studentController: students,
        attendanceController: attendance,
      ),
    );

    final navigationBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: navigationBar, matching: find.text('Attendance')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ali'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('attendancePreviousDateButton')),
    );
    await tester.pumpAndSettle();
    expect(attendance.selectedDate, previousDate);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Leave'))
          .selected,
      isTrue,
    );

    await tester.tap(find.byKey(const ValueKey('attendanceNextDateButton')));
    await tester.pumpAndSettle();
    expect(attendance.selectedDate, today);
    expect(attendance.statuses, isEmpty);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Present'));
    await tester.pumpAndSettle();
    expect(
      attendance.statuses[students.students.single.id],
      AttendanceStatus.present,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'Absent'));
    await tester.pumpAndSettle();
    expect(
      attendance.statuses[students.students.single.id],
      AttendanceStatus.absent,
    );

    await tester.tap(find.byTooltip('Attendance history for Ali'));
    await tester.pumpAndSettle();
    expect(find.text('Ali attendance history'), findsOneWidget);
    expect(find.text('Absent'), findsWidgets);
  });

  testWidgets('fees defaults to unpaid and saves monthly status', (
    tester,
  ) async {
    final students = StudentController.empty();
    await students.addStudent('Ali');
    final fees = FeeController.empty();
    await fees.selectMonth(DateTime.now());

    await tester.pumpWidget(
      await _createApp(
        initialName: 'Hafiz',
        studentController: students,
        feeController: fees,
      ),
    );

    final navigationBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: navigationBar, matching: find.text('Fees')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('feesScreenTitle')), findsOneWidget);
    expect(find.text('Ali'), findsOneWidget);
    expect(find.text('Unpaid'), findsWidgets);
    expect(find.byIcon(Icons.cancel), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<FeeStatus>),
        matching: find.text('Paid'),
      ),
    );
    await tester.pumpAndSettle();

    expect(fees.statuses[students.students.single.id], FeeStatus.paid);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('feesPreviousMonthButton')));
    await tester.pumpAndSettle();
    expect(fees.statuses, isEmpty);
    expect(find.text('Unpaid'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('feesNextMonthButton')));
    await tester.pumpAndSettle();
    expect(fees.statuses[students.students.single.id], FeeStatus.paid);

    await tester.tap(find.byTooltip('Fee history for Ali'));
    await tester.pumpAndSettle();
    expect(find.text('Ali fee history'), findsOneWidget);
  });

  testWidgets('lays out the app at a narrow phone width', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(await _createApp(initialName: 'Hafiz'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('reports empty state and charts fit a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(await _createApp(initialName: 'Hafiz'));
    final navigationBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: navigationBar, matching: find.text('Reports')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No students yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Class'));
    await tester.pumpAndSettle();
    expect(find.text('Total students'), findsOneWidget);
    expect(
      find.text('No students with low attendance this month.'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'Fees'));
    await tester.pumpAndSettle();
    expect(
      find.text('Add students to view monthly fees reports.'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              ReportDoughnutChart(
                title: 'Attendance',
                slices: ReportChartData.attendanceDistribution(
                  const AttendanceCountSummary(present: 2, absent: 1, leave: 1),
                ),
              ),
              ReportBarChart(
                title: 'Daily counts',
                entries: const [
                  ReportBarEntry(
                    label: '1',
                    hasData: true,
                    values: {
                      ReportChartCategory.present: 1,
                      ReportChartCategory.absent: 0,
                      ReportChartCategory.leave: 0,
                    },
                  ),
                  ReportBarEntry(
                    label: '2',
                    hasData: true,
                    values: {
                      ReportChartCategory.present: 0,
                      ReportChartCategory.absent: 1,
                      ReportChartCategory.leave: 0,
                    },
                  ),
                ],
                categories: const [
                  ReportChartCategory.present,
                  ReportChartCategory.absent,
                  ReportChartCategory.leave,
                ],
              ),
              const ReportLineChart(
                title: 'Monthly trend',
                entries: [
                  ReportLineEntry(label: 'Oct', value: 75),
                  ReportLineEntry(label: 'Nov', value: null),
                  ReportLineEntry(label: 'Dec', value: 50),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No chart data for this period.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fee chart adapts month labels to available width', (
    tester,
  ) async {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final entries = [
      for (final month in months)
        ReportBarEntry(
          label: '$month 26',
          hasData: true,
          values: const {
            ReportChartCategory.paid: 1,
            ReportChartCategory.unpaid: 1,
          },
        ),
    ];

    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> pumpFeeChart() async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ReportBarChart(
              title: 'Paid and Unpaid · recent 12 months',
              entries: entries,
              categories: const [
                ReportChartCategory.paid,
                ReportChartCategory.unpaid,
              ],
              responsiveMonthLabels: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pumpFeeChart();
    for (final month in ['Jan', 'Mar', 'May', 'Jul', 'Sep', 'Nov']) {
      expect(find.text(month), findsOneWidget);
    }
    expect(find.text('Feb'), findsNothing);

    final narrowChart = tester.widget<BarChart>(find.byType(BarChart));
    expect(narrowChart.data.barGroups, hasLength(12));
    expect(
      narrowChart.data.barGroups.every((group) => group.barRods.length == 2),
      isTrue,
    );

    tester.view.physicalSize = const Size(600, 640);
    await pumpFeeChart();
    for (final month in months) {
      expect(find.text(month), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('validates the name and skips onboarding after saving', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final initialController = HafizProfileController(
      HafizProfileRepository(preferences),
    );
    await initialController.load();

    await tester.pumpWidget(await _createAppFromProfile(initialController));
    expect(find.text('Welcome to Hifaz Tracker'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onboardingContinueButton')));
    await tester.pumpAndSettle();
    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Welcome to Hifaz Tracker'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('onboardingNameField')),
      '  Hafiz Ahmad  ',
    );
    await tester.tap(find.byKey(const ValueKey('onboardingContinueButton')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Hafiz Ahmad'), findsOneWidget);
    expect(find.text('Welcome to Hifaz Tracker'), findsNothing);

    final returningController = HafizProfileController(
      HafizProfileRepository(preferences),
    );
    await returningController.load();
    await tester.pumpWidget(await _createAppFromProfile(returningController));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Hifaz Tracker'), findsNothing);
    expect(find.text('Welcome, Hafiz Ahmad'), findsOneWidget);
  });

  testWidgets('settings updates the name shown on Home', (tester) async {
    await tester.pumpWidget(await _createApp(initialName: 'Hafiz Ahmad'));

    final navigationBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: navigationBar, matching: find.text('Settings')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('settingsNameField')),
      'Hafiz Yusuf',
    );
    await tester.tap(find.byKey(const ValueKey('settingsSaveNameButton')));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(of: navigationBar, matching: find.text('Home')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Hafiz Yusuf'), findsOneWidget);
  });

  testWidgets('settings validates a blank name without changing the profile', (
    tester,
  ) async {
    await tester.pumpWidget(await _createApp(initialName: 'Hafiz Ahmad'));
    final navigationBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: navigationBar, matching: find.text('Settings')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('settingsNameField')), '');
    await tester.tap(find.byKey(const ValueKey('settingsSaveNameButton')));
    await tester.pumpAndSettle();

    expect(find.text('Name is required'), findsOneWidget);
    await tester.tap(
      find.descendant(of: navigationBar, matching: find.text('Home')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Hafiz Ahmad'), findsOneWidget);
  });

  testWidgets('adds, edits, and deletes a student on Home', (tester) async {
    await tester.pumpWidget(await _createApp(initialName: 'Hafiz'));

    expect(find.text('No students yet'), findsOneWidget);
    expect(find.text('0 students'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('homeAddStudentButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('studentFormSaveButton')));
    await tester.pumpAndSettle();
    expect(find.text('Name is required'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('studentNameField')),
      '  Ahmad Ali  ',
    );
    await tester.tap(find.byKey(const ValueKey('studentFormSaveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Ahmad Ali'), findsOneWidget);
    expect(find.text('1 student'), findsOneWidget);
    expect(find.text('No students yet'), findsNothing);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('studentNameField')),
      'Ahmad Raza',
    );
    await tester.tap(find.byKey(const ValueKey('studentFormSaveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Ahmad Raza'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Delete Student'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirmStudentDeleteButton')));
    await tester.pumpAndSettle();

    expect(find.text('No students yet'), findsOneWidget);
    expect(find.text('0 students'), findsOneWidget);
  });

  testWidgets('student form ignores repeated Done while saving', (
    tester,
  ) async {
    final saveCompleter = Completer<bool>();
    var saveCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (_) => StudentFormDialog(
                    onSave: (_) {
                      saveCalls++;
                      return saveCompleter.future;
                    },
                  ),
                );
              },
              child: const Text('Open student form'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open student form'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('studentNameField')),
      'Ahmad Ali',
    );

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(saveCalls, 1);
    expect(find.byType(AlertDialog), findsOneWidget);

    saveCompleter.complete(true);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('deleting a student prunes attendance and fee caches', (
    tester,
  ) async {
    final now = DateTime(2026);
    final deleted = Student(
      id: 101,
      name: 'Ali',
      createdAt: now,
      updatedAt: now,
    );
    final retained = Student(
      id: 202,
      name: 'Usman',
      createdAt: now,
      updatedAt: now,
    );
    final students = _HomeStudentController([deleted, retained]);
    final attendance = AttendanceController.empty();
    final fees = FeeController.empty();

    await attendance.saveStatus(deleted.id, AttendanceStatus.present);
    await attendance.saveStatus(retained.id, AttendanceStatus.absent);
    await attendance.ensureTodayLoaded();
    await fees.saveStatus(deleted.id, FeeStatus.paid);
    await fees.saveStatus(retained.id, FeeStatus.unpaid);

    await tester.pumpWidget(
      await _createApp(
        initialName: 'Hafiz',
        studentController: students,
        attendanceController: attendance,
        feeController: fees,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ValueKey('studentDeleteButton-${deleted.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirmStudentDeleteButton')));
    await tester.pumpAndSettle();

    expect(attendance.statuses.containsKey(deleted.id), isFalse);
    expect(attendance.statuses[retained.id], AttendanceStatus.absent);
    expect(attendance.todayStatuses?.containsKey(deleted.id), isFalse);
    expect(attendance.todayStatuses?[retained.id], AttendanceStatus.absent);
    expect(fees.statuses.containsKey(deleted.id), isFalse);
    expect(fees.statuses[retained.id], FeeStatus.unpaid);
  });
}
