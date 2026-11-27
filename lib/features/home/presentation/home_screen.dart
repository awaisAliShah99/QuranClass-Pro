import 'package:flutter/material.dart';

import 'package:hifaz_tracker/core/widgets/feature_placeholder_content.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/state/hafiz_profile_controller.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.watch<HafizProfileController>().name!;

    return SafeArea(
      child: FeaturePlaceholderContent(
        title: 'Home',
        description: 'Your student and attendance overview will appear here.',
        icon: Icons.home_outlined,
        additionalContent: Text(
          'Welcome, $name',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
