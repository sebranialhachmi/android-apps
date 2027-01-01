import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import 'config.dart';
import 'data/app_data.dart';
import 'data/cloud.dart';
import 'data/tasks.dart';
import 'pages/root_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Reminders.smallIcon = 'ic_stat_notify';
  final store = await LocalStore.open();
  final data = AppData(store); // يضبط اللغة والعملة قبل أول إطار
  await Cloud.instance.init(data);
  if (_selfTestReminder) await _scheduleSelfTest(data);
  runApp(
    CoreApp(
      config: appConfig,
      home: RootPage(data: data),
    ),
  );
}

/// لاختبار GitHub فقط (نسخة تُبنى بـ --dart-define=SELFTEST_REMINDER=true): مهمة بتذكير بعد 3 دقائق،
/// ثم يُغلق التطبيق وتُطفأ الشاشة ويُنتظر الإشعار. لا تعمل في النسخ العادية.
const _selfTestReminder = bool.fromEnvironment('SELFTEST_REMINDER');

Future<void> _scheduleSelfTest(AppData data) async {
  final now = DateTime.now();
  final at = now.add(const Duration(minutes: 3));
  await data.upsertTask(TaskItem(
    id: 'selftest',
    title: 'SELFTEST_REMINDER',
    start: TaskItem.dateOnly(at),
    remind: true,
    timeMin: at.hour * 60 + at.minute,
  ));
  // ignore: avoid_print
  print('SELFTEST scheduled for ${at.hour}:${at.minute} exact=${await Reminders.instance.canExact()}');
}
