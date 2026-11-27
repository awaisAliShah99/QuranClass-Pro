import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/app/app.dart';
import 'package:hifaz_tracker/features/onboarding/data/hafiz_profile_repository.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/state/hafiz_profile_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<HifazTrackerApp> _createApp({String? initialName}) async {
  SharedPreferences.setMockInitialValues(
    initialName == null ? {} : {'hafiz_name': initialName},
  );
  final preferences = await SharedPreferences.getInstance();
  final controller = HafizProfileController(
    HafizProfileRepository(preferences),
  );
  await controller.load();
  return HifazTrackerApp(profileController: controller);
}

void main() {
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
    expect(
      find.text(
        'Attendance recording and history will be added in a future step.',
      ),
      findsOneWidget,
    );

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
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        mode,
      );
    }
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

  testWidgets('validates the name and skips onboarding after saving', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final initialController = HafizProfileController(
      HafizProfileRepository(preferences),
    );
    await initialController.load();

    await tester.pumpWidget(
      HifazTrackerApp(profileController: initialController),
    );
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
    await tester.pumpWidget(
      HifazTrackerApp(profileController: returningController),
    );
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
}
