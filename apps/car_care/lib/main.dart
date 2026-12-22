import 'package:app_core/app_core.dart';
import 'package:cloud_sync/cloud_sync.dart';
import 'package:flutter/material.dart';

import 'config.dart';
import 'pages/home_page.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = CarStore(await LocalStore.open());
  await CloudSync.instance.init(app: 'car_care', exportData: store.exportMap, importData: store.importMap);
  runApp(CoreApp(config: appConfig, home: HomePage(store: store)));
}
