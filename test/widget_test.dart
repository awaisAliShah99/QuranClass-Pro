import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/app/app.dart';

void main() {
  testWidgets('shows all primary navigation destinations', (tester) async {
    await tester.pumpWidget(const HifazTrackerApp());

    expect(
      find.text('Your student and attendance overview will appear here.'),
      findsOneWidget,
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
    await tester.pumpWidget(const HifazTrackerApp());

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

    await tester.pumpWidget(const HifazTrackerApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
