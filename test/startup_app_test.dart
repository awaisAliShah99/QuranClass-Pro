import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/app/startup_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'shows loading immediately and recovers after preferences failure',
    (tester) async {
      var preferenceAttempts = 0;

      await tester.pumpWidget(
        StartupApp(
          preferencesLoader: () async {
            preferenceAttempts++;
            throw StateError('Preferences unavailable');
          },
          databaseLoader: () async {
            throw StateError('Database unavailable');
          },
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await _pumpStartup(tester);
      expect(find.text('Could not start the app'), findsOneWidget);
      expect(preferenceAttempts, 1);
    },
  );

  testWidgets('retry reuses preferences and advances to database stage', (
    tester,
  ) async {
    var preferenceAttempts = 0;
    var databaseAttempts = 0;

    await tester.pumpWidget(
      StartupApp(
        preferencesLoader: () async {
          preferenceAttempts++;
          if (preferenceAttempts == 1) {
            throw StateError('Preferences unavailable');
          }
          return SharedPreferences.getInstance();
        },
        databaseLoader: () async {
          databaseAttempts++;
          throw StateError('Database unavailable');
        },
      ),
    );

    await _pumpStartup(tester);
    await tester.tap(find.byKey(const ValueKey('startupRetryButton')));
    await _pumpStartup(tester);

    expect(preferenceAttempts, 2);
    expect(databaseAttempts, 1);
    expect(find.textContaining('Existing database records'), findsOneWidget);
  });

  testWidgets('profile failure uses a localized recovery message', (
    tester,
  ) async {
    var profileAttempts = 0;

    await tester.pumpWidget(
      StartupApp(
        profileLoader: (controller) async {
          profileAttempts++;
          throw StateError('Profile unavailable');
        },
      ),
    );

    await _pumpStartup(tester);

    expect(profileAttempts, 1);
    expect(find.textContaining('Hafiz profile'), findsOneWidget);
  });

  testWidgets('Urdu startup recovery is RTL localized', (tester) async {
    SharedPreferences.setMockInitialValues({'app_locale': 'ur'});

    await tester.pumpWidget(
      StartupApp(
        databaseLoader: () async {
          throw StateError('Database unavailable');
        },
      ),
    );

    await _pumpStartup(tester);

    final title = find.text('ایپ شروع نہیں ہو سکی');
    expect(title, findsOneWidget);
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);
  });
}

Future<void> _pumpStartup(WidgetTester tester) async {
  for (var index = 0; index < 20; index++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
