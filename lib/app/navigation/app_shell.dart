import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:hifaz_tracker/app/navigation/app_destination.dart';
import 'package:hifaz_tracker/features/attendance/presentation/attendance_screen.dart';
import 'package:hifaz_tracker/features/fees/presentation/fees_screen.dart';
import 'package:hifaz_tracker/features/home/presentation/home_screen.dart';
import 'package:hifaz_tracker/features/reports/presentation/reports_screen.dart';
import 'package:hifaz_tracker/features/reports/presentation/state/reports_controller.dart';
import 'package:hifaz_tracker/features/settings/presentation/settings_screen.dart';
import 'package:hifaz_tracker/l10n/app_localizations.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const List<Widget> _screens = [
    HomeScreen(),
    AttendanceScreen(),
    FeesScreen(),
    ReportsScreen(),
    SettingsScreen(),
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
          if (index == AppDestination.reports.index) {
            unawaited(context.read<ReportsController>().refresh());
          }
        },
        destinations: [
          for (final destination in AppDestination.values)
            NavigationDestination(
              icon: Icon(destination.icon),
              label: destination.localizedLabel(localizations),
            ),
        ],
      ),
    );
  }
}
