import 'package:flutter/material.dart';

import 'package:hifaz_tracker/core/widgets/feature_placeholder_content.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: FeaturePlaceholderContent(
        title: 'Home',
        description: 'Your student and attendance overview will appear here.',
        icon: Icons.home_outlined,
      ),
    );
  }
}
