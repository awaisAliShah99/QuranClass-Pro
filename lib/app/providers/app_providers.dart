import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:hifaz_tracker/core/theme/app_theme_controller.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/state/hafiz_profile_controller.dart';

class AppProviders extends StatelessWidget {
  const AppProviders({
    required this.child,
    required this.profileController,
    super.key,
  });

  final Widget child;
  final HafizProfileController profileController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppThemeController()),
        ChangeNotifierProvider.value(value: profileController),
      ],
      child: child,
    );
  }
}
