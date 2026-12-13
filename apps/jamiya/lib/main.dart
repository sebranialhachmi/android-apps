import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import 'config.dart';
import 'pages/home_page.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = JamiyaStore(await LocalStore.open());
  runApp(CoreApp(config: appConfig, home: HomePage(store: store)));
}
