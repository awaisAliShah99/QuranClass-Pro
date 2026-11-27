import 'package:flutter/material.dart';

import 'package:hifaz_tracker/core/widgets/feature_placeholder_content.dart';
import 'package:hifaz_tracker/core/widgets/theme_mode_selector.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: FeaturePlaceholderContent(
        title: 'Settings',
        description: 'Application preferences will appear here.',
        icon: Icons.settings_outlined,
        additionalContent: ThemeModeSelector(),
      ),
    );
  }
}
