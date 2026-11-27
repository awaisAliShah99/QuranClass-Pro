import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:hifaz_tracker/core/theme/app_theme_controller.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/state/hafiz_profile_controller.dart';
import 'package:hifaz_tracker/features/students/presentation/state/student_controller.dart';

class AppProviders extends StatelessWidget {
  const AppProviders({
    required this.child,
    required this.profileController,
    required this.studentController,
    super.key,
  });

  final Widget child;
  final HafizProfileController profileController;
  final StudentController studentController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppThemeController()),
        ChangeNotifierProvider.value(value: profileController),
        ChangeNotifierProvider.value(value: studentController),
      ],
      child: child,
    );
  }
}
