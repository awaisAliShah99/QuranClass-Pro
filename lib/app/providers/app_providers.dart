import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:hifaz_tracker/core/theme/app_theme_controller.dart';

class AppProviders extends StatelessWidget {
  const AppProviders({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppThemeController(),
      child: child,
    );
  }
}
