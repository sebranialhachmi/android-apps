import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import 'config.dart';
import 'pages/root_page.dart';
import 'state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LocalStore.open();
  runApp(CoreApp(config: appConfig, home: RootPage(state: AppState(store))));
}
