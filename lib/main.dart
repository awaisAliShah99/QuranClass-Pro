import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'features/onboarding/data/hafiz_profile_repository.dart';
import 'features/onboarding/presentation/state/hafiz_profile_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final profileController = HafizProfileController(
    HafizProfileRepository(preferences),
  );
  await profileController.load();

  runApp(HifazTrackerApp(profileController: profileController));
}
