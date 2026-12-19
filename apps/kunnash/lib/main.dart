import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import 'config.dart';
import 'data/app_data.dart';
import 'pages/root_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LocalStore.open();
  final data = AppData(store); // يضبط اللغة والعملة قبل أول إطار
  runApp(
    CoreApp(
      config: appConfig,
      home: RootPage(data: data),
    ),
  );
}
