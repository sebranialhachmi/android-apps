import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import 'config.dart';
import 'data/app_data.dart';
import 'data/cloud.dart';
import 'pages/root_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Reminders.smallIcon = 'ic_stat_notify';
  final store = await LocalStore.open();
  final data = AppData(store); // يضبط اللغة والعملة قبل أول إطار
  await Cloud.instance.init(data);
  runApp(
    CoreApp(
      config: appConfig,
      home: RootPage(data: data),
    ),
  );
}
