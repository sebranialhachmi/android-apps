// يجرب أن تذكير «مهامي» يظهر فعلًا كإشعار على هاتف أندرويد (محاكي في GitHub Actions).
// التشغيل: flutter test integration_test/reminder_test.dart -d <جهاز>
import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kunnash/data/app_data.dart';
import 'package:kunnash/data/tasks.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<bool> waitFor(int id, Duration max) async {
  final end = DateTime.now().add(max);
  while (DateTime.now().isBefore(end)) {
    if ((await Reminders.instance.activeIds()).contains(id)) return true;
    await Future<void>.delayed(const Duration(seconds: 3));
  }
  return false;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const exactExpected = bool.fromEnvironment('EXPECT_EXACT');

  testWidgets('مهمة بتذكير بعد دقيقتين يظهر إشعارها', (tester) async {
    Reminders.smallIcon = 'ic_stat_notify';
    SharedPreferences.setMockInitialValues({});
    final d = AppData(await LocalStore.open());
    final now = DateTime.now();
    final at = now.add(const Duration(minutes: 2));
    if (at.day != now.day) return; // قرب منتصف الليل: نتخطى
    final exact = await Reminders.instance.canExact();
    // ignore: avoid_print
    print('REMINDER_TEST exact=$exact notificationsEnabled=${await Reminders.instance.enabled()}');
    if (exactExpected) expect(exact, isTrue);
    final t = TaskItem(
      id: 'it-${now.millisecondsSinceEpoch}',
      title: 'اختبار التذكير',
      start: TaskItem.dateOnly(now),
      remind: true,
      timeMin: at.hour * 60 + at.minute,
    );
    await d.upsertTask(t);
    final id = Reminders.idFor('task-${t.id}-${TaskItem.dayKey(now)}');
    final shown = await waitFor(id, Duration(minutes: exact ? 4 : 12));
    // ignore: avoid_print
    print('REMINDER_TEST shown=$shown after=${DateTime.now().difference(at).inSeconds}s');
    expect(shown, isTrue, reason: 'الإشعار لم يظهر');
  }, timeout: const Timeout(Duration(minutes: 15)));
}
