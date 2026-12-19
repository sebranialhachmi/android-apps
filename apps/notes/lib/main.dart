import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import 'config.dart';
import 'notes.dart';
import 'pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LocalStore.open();
  runApp(CoreApp(config: appConfig, home: HomePage(notes: NotesStore(store))));
}
