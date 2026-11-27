import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:hifaz_tracker/core/theme/app_theme_controller.dart';
import 'package:hifaz_tracker/l10n/app_localizations.dart';

class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppThemeController>();
    final localizations = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          localizations.appearance,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        SegmentedButton<ThemeMode>(
          segments: [
            ButtonSegment(
              value: ThemeMode.system,
              label: Text(localizations.system),
            ),
            ButtonSegment(
              value: ThemeMode.light,
              label: Text(localizations.light),
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              label: Text(localizations.dark),
            ),
          ],
          selected: {controller.themeMode},
          onSelectionChanged: (selection) =>
              unawaited(_setThemeMode(context, selection.first)),
        ),
      ],
    );
  }

  Future<void> _setThemeMode(BuildContext context, ThemeMode mode) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context)!.preferencesSaveFailed;
    try {
      await context.read<AppThemeController>().setThemeMode(mode);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
