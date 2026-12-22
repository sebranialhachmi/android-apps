import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import 'config.dart';
import 'pages/root_page.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = ShiftStore(await LocalStore.open());
  runApp(CoreApp(config: appConfig, home: RootPage(store: store)));
}
