import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// تذكيرات محلية على الجهاز (بدون إنترنت).
///
/// نستعمل التوقيت غير الدقيق (inexact) عمدًا: لا يحتاج صلاحية المنبهات
/// الدقيقة التي تقيّدها Google Play، والتذكير قد يتأخر دقائق قليلة فقط.
class Reminders {
  Reminders._();
  static final Reminders instance = Reminders._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _channel = AndroidNotificationDetails(
    'reminders',
    'التذكيرات',
    channelDescription: 'تذكيرات المواعيد التي تضيفها في التطبيق',
    importance: Importance.high,
    priority: Priority.high,
  );

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  /// يطلب صلاحية الإشعارات (أندرويد 13 فأحدث). يُستدعى عندما يضيف المستخدم
  /// أول تذكير، وليس عند فتح التطبيق.
  Future<bool> requestPermission() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  /// يجدول تذكيرًا في وقت محدد. إذا كان الوقت قد مضى لا يفعل شيئًا.
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
  }) async {
    await init();
    if (!at.isAfter(DateTime.now())) return;
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
      notificationDetails: const NotificationDetails(android: _channel),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancel(int id) async {
    await init();
    await _plugin.cancel(id: id);
  }

  /// رقم صحيح ثابت من نص (لربط التذكير بعنصر معين).
  /// نستعمل FNV-1a بدل hashCode حتى يبقى الرقم نفسه بعد تحديث التطبيق.
  static int idFor(String key) {
    var h = 0x811c9dc5;
    for (final c in key.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return h & 0x7fffffff;
  }
}
