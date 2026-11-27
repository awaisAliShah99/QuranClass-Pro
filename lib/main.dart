import 'package:flutter/widgets.dart';

import 'app/startup_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StartupApp());
}
