import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'package:hifaz_tracker/app/app.dart';
import 'package:hifaz_tracker/core/database/app_database.dart';
import 'package:hifaz_tracker/core/preferences/settings_preferences_repository.dart';
import 'package:hifaz_tracker/core/theme/app_theme.dart';
import 'package:hifaz_tracker/core/theme/app_theme_controller.dart';
import 'package:hifaz_tracker/features/attendance/data/attendance_repository.dart';
import 'package:hifaz_tracker/features/attendance/presentation/state/attendance_controller.dart';
import 'package:hifaz_tracker/features/fees/data/fee_repository.dart';
import 'package:hifaz_tracker/features/fees/presentation/state/fee_controller.dart';
import 'package:hifaz_tracker/features/onboarding/data/hafiz_profile_repository.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/state/hafiz_profile_controller.dart';
import 'package:hifaz_tracker/features/reports/data/reports_repository.dart';
import 'package:hifaz_tracker/features/reports/presentation/state/reports_controller.dart';
import 'package:hifaz_tracker/features/settings/presentation/state/app_locale_controller.dart';
import 'package:hifaz_tracker/features/students/data/student_repository.dart';
import 'package:hifaz_tracker/features/students/presentation/state/student_controller.dart';
import 'package:hifaz_tracker/l10n/app_localizations.dart';

typedef SharedPreferencesLoader = Future<SharedPreferences> Function();
typedef DatabaseLoader = Future<Database> Function();
typedef ProfileLoader = Future<void> Function(
  HafizProfileController controller,
);
typedef StudentLoader = Future<void> Function(StudentController controller);

enum StartupStage {
  preferences,
  preferencesConfig,
  profile,
  database,
  students,
  controllers,
}

class StartupApp extends StatefulWidget {
  const StartupApp({
    this.preferencesLoader,
    this.databaseLoader,
    this.profileLoader,
    this.studentLoader,
    super.key,
  });

  final SharedPreferencesLoader? preferencesLoader;
  final DatabaseLoader? databaseLoader;
  final ProfileLoader? profileLoader;
  final StudentLoader? studentLoader;

  @override
  State<StartupApp> createState() => _StartupAppState();
}

class _StartupAppState extends State<StartupApp> {
  bool _isInitializing = true;
  bool _initializationRunning = false;
  bool _startupSucceeded = false;
  StartupStage _currentStage = StartupStage.preferences;
  StartupStage? _failedStage;
  Locale _activeLocale = const Locale('en');

  SharedPreferences? _preferences;
  SettingsPreferencesRepository? _settingsRepository;
  AppThemeController? _themeController;
  AppLocaleController? _localeController;
  HafizProfileController? _profileController;
  Database? _database;
  StudentController? _studentController;
  AttendanceController? _attendanceController;
  FeeController? _feeController;
  ReportsController? _reportsController;

  bool _preferencesReady = false;
  bool _preferencesConfigReady = false;
  bool _profileReady = false;
  bool _databaseReady = false;
  bool _studentsReady = false;
  bool _controllersReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_initialize(StartupStage.preferences));
      }
    });
  }

  Future<void> _initialize(StartupStage resumeStage) async {
    if (_initializationRunning || _startupSucceeded) {
      return;
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _initializationRunning = true;
      _isInitializing = true;
      _failedStage = null;
      _currentStage = resumeStage;
    });

    try {
      for (final stage in StartupStage.values) {
        if (stage.index < resumeStage.index) {
          continue;
        }

        if (!mounted) {
          return;
        }
        setState(() => _currentStage = stage);
        await _runStage(stage);
      }

      if (!mounted) {
        return;
      }
      setState(() {
        _initializationRunning = false;
        _startupSucceeded = true;
        _isInitializing = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _initializationRunning = false;
        _isInitializing = false;
        _failedStage = _currentStage;
      });
    }
  }

  Future<void> _runStage(StartupStage stage) async {
    switch (stage) {
      case StartupStage.preferences:
        if (_preferencesReady) {
          return;
        }
        final loader =
            widget.preferencesLoader ?? SharedPreferences.getInstance;
        _preferences = await loader();
        _preferencesReady = true;
        break;
      case StartupStage.preferencesConfig:
        if (_preferencesConfigReady) {
          return;
        }
        final preferences = _preferences!;
        _settingsRepository ??= SettingsPreferencesRepository(preferences);
        _themeController ??= AppThemeController(_settingsRepository!);
        _localeController ??= AppLocaleController(_settingsRepository!);
        await _themeController!.load();
        await _localeController!.load();
        _activeLocale = _localeController!.locale;
        _preferencesConfigReady = true;
        if (mounted) {
          setState(() {});
        }
        break;
      case StartupStage.profile:
        if (_profileReady) {
          return;
        }
        final preferences = _preferences!;
        _profileController ??= HafizProfileController(
          HafizProfileRepository(preferences),
        );
        final loader =
            widget.profileLoader ??
            (HafizProfileController controller) => controller.load();
        await loader(_profileController!);
        _profileReady = true;
        break;
      case StartupStage.database:
        if (_databaseReady) {
          return;
        }
        final loader = widget.databaseLoader ?? AppDatabase.open;
        _database = await loader();
        _databaseReady = true;
        break;
      case StartupStage.students:
        if (_studentsReady) {
          return;
        }
        final database = _database!;
        _studentController ??= StudentController(StudentRepository(database));
        final loader =
            widget.studentLoader ??
            (StudentController controller) => controller.load();
        await loader(_studentController!);
        _studentsReady = true;
        break;
      case StartupStage.controllers:
        if (_controllersReady) {
          return;
        }
        final database = _database!;
        _attendanceController ??= AttendanceController(
          AttendanceRepository(database),
        );
        _feeController ??= FeeController(FeeRepository(database));
        _reportsController ??= ReportsController(
          ReportsRepository(
            students: StudentRepository(database),
            attendance: AttendanceRepository(database),
            fees: FeeRepository(database),
          ),
        );
        _controllersReady = true;
        break;
    }
  }

  void _retry() {
    final stage = _failedStage;
    if (_initializationRunning || stage == null) {
      return;
    }
    unawaited(_initialize(stage));
  }

  @override
  Widget build(BuildContext context) {
    if (_startupSucceeded) {
      return HifazTrackerApp(
        themeController: _themeController!,
        localeController: _localeController!,
        profileController: _profileController!,
        studentController: _studentController!,
        attendanceController: _attendanceController!,
        feeController: _feeController!,
        reportsController: _reportsController!,
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: _activeLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeController?.themeMode ?? ThemeMode.system,
      home: _isInitializing
          ? const _StartupLoadingScreen()
          : _StartupRecoveryScreen(stage: _failedStage, onRetry: _retry),
    );
  }
}

class _StartupLoadingScreen extends StatelessWidget {
  const _StartupLoadingScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Text(
                localizations.startupLoadingTitle,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  localizations.startupLoadingMessage,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartupRecoveryScreen extends StatelessWidget {
  const _StartupRecoveryScreen({required this.stage, required this.onRetry});

  final StartupStage? stage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        localizations.startupErrorTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _errorMessage(localizations),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        key: const ValueKey('startupRetryButton'),
                        onPressed: onRetry,
                        icon: const Icon(Icons.refresh),
                        label: Text(localizations.startupRetry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _errorMessage(AppLocalizations localizations) => switch (stage) {
    StartupStage.preferences ||
    StartupStage.preferencesConfig => localizations.startupErrorPreferences,
    StartupStage.profile => localizations.startupErrorProfile,
    StartupStage.database => localizations.startupErrorDatabase,
    StartupStage.students => localizations.startupErrorStudents,
    StartupStage.controllers => localizations.startupErrorGeneric,
    null => localizations.startupErrorGeneric,
  };
}
