import 'package:flutter/material.dart';

enum AppDestination {
  home,
  attendance,
  fees,
  reports,
  settings;

  String get label => switch (this) {
    AppDestination.home => 'Home',
    AppDestination.attendance => 'Attendance',
    AppDestination.fees => 'Fees',
    AppDestination.reports => 'Reports',
    AppDestination.settings => 'Settings',
  };

  IconData get icon => switch (this) {
    AppDestination.home => Icons.home_outlined,
    AppDestination.attendance => Icons.fact_check_outlined,
    AppDestination.fees => Icons.payments_outlined,
    AppDestination.reports => Icons.bar_chart_outlined,
    AppDestination.settings => Icons.settings_outlined,
  };
}
