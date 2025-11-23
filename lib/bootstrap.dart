import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/di/app_dependencies.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDependencies.init();
  final initialSession = AppDependencies.tokenStorage.readSession();
  runApp(App(initialSession: initialSession));
}
