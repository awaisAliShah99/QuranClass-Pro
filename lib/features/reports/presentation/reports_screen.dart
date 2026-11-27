import 'package:flutter/material.dart';

import 'package:hifaz_tracker/core/widgets/feature_placeholder_content.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: FeaturePlaceholderContent(
        title: 'Reports',
        description: 'Attendance summaries will be added in a future step.',
        icon: Icons.bar_chart_outlined,
      ),
    );
  }
}
