import 'package:flutter/material.dart';
import 'package:hifaz_tracker/l10n/app_localizations.dart';

enum AppDestination {
  home,
  attendance,
  fees,
  reports,
  settings;

  String localizedLabel(AppLocalizations localizations) => switch (this) {
    AppDestination.home => localizations.home,
    AppDestination.attendance => localizations.attendance,
    AppDestination.fees => localizations.fees,
    AppDestination.reports => localizations.reports,
    AppDestination.settings => localizations.settings,
  };

  IconData get icon => switch (this) {
    AppDestination.home => Icons.home_outlined,
    AppDestination.attendance => Icons.fact_check_outlined,
    AppDestination.fees => Icons.payments_outlined,
    AppDestination.reports => Icons.bar_chart_outlined,
    AppDestination.settings => Icons.settings_outlined,
  };
}
