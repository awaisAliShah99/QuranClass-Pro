import 'package:flutter/material.dart';

import 'package:hifaz_tracker/core/widgets/feature_placeholder_content.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: FeaturePlaceholderContent(
        title: 'Attendance',
        description:
            'Attendance recording and history will be added in a future step.',
        icon: Icons.fact_check_outlined,
      ),
    );
  }
}
