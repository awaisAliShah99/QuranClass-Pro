import 'package:flutter/material.dart';

import 'package:hifaz_tracker/core/widgets/feature_placeholder_content.dart';

class FeesScreen extends StatelessWidget {
  const FeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: FeaturePlaceholderContent(
        title: 'Fees',
        description:
            'Monthly fee status tracking will be added in a future step.',
        icon: Icons.payments_outlined,
      ),
    );
  }
}
