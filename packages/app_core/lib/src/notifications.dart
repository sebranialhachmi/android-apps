import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// تذكيرات محلية على الجهاز (بدون إنترنت).
///
/// التوقيت دقيق (exact) إذا سمح المستخدم بـ«المنبهات والتذكيرات» للتطبيق
/// (التطبيقات التي تعلن SCHEDULE_EXACT_ALARM فقط)، وإلا غير دقيق وقد يتأخر قليلًا.
class Reminders {
  Reminders._();
  static final Reminders instance = Reminders._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// أيقونة الإشعار الصغيرة. التطبيق الذي عنده أيقونة بيضاء خاصة يغيّرها قبل أول استعمال.
  static String smallIcon = '@mipmap/ic_launcher';

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  static const _channel = AndroidNotificationDetails(
    // قناة جديدة بأعلى أهمية (لا يمكن رفع أهمية قناة بعد إنشائها، فغيّرنا اسمها).
    'reminders_v2',
    'التذكيرات',
    channelDescription: 'تذكيرات المواعيد التي تضيفها في التطبيق',
    importance: Importance.max,
    priority: Priority.max,
    category: AndroidNotificationCategory.reminder,
    visibility: NotificationVisibility.public,
  );

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: InitializationSettings(android: AndroidInitializationSettings(smallIcon)),
    );
    _ready = true;
  }

  /// يطلب صلاحية الإشعارات (أندرويد 13 فأحدث). يُستدعى عندما يضيف المستخدم
  /// أول تذكير، وليس عند فتح التطبيق.
  Future<bool> requestPermission() async {
    await init();
    return await _android?.requestNotificationsPermission() ?? true;
  }

  /// هل الإشعارات مسموحة لهذا التطبيق الآن؟
  Future<bool> enabled() async {
    await init();
    return await _android?.areNotificationsEnabled() ?? true;
  }

  /// هل يمكن جدولة تذكير في دقيقته بالضبط؟ (أندرويد 12 فأحدث يحتاج إذن «المنبهات والتذكيرات»).
  Future<bool> canExact() async {
    await init();
    try {
      return await _android?.canScheduleExactNotifications() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// يفتح صفحة «المنبهات والتذكيرات» في إعدادات الهاتف لهذا التطبيق.
  Future<bool> requestExactPermission() async {
    await init();
    try {
      return await _android?.requestExactAlarmsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// عدد التذكيرات المجدولة في الهاتف الآن.
  Future<int> pendingCount() async {
    await init();
    try {
      return (await _plugin.pendingNotificationRequests()).length;
    } catch (_) {
      return -1;
    }
  }

  /// أرقام الإشعارات الظاهرة الآن (للاختبارات).
  Future<List<int>> activeIds() async {
    await init();
    final list = await _android?.getActiveNotifications() ?? const [];
    return [for (final n in list) if (n.id != null) n.id!];
  }

  /// يجدول تذكيرًا في وقت محدد. إذا كان الوقت قد مضى لا يفعل شيئًا.
  Future<void> schedule({required int id, required String title, required String body, required DateTime at}) async {
    await init();
    if (!at.isAfter(DateTime.now())) return;
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
      notificationDetails: const NotificationDetails(android: _channel),
      // alarmClock: أقوى طريقة في أندرويد، تعمل والتطبيق مغلق والشاشة مطفأة، ولا تؤجلها أوضاع توفير البطارية.
      androidScheduleMode: await canExact() ? AndroidScheduleMode.alarmClock : AndroidScheduleMode.inexactAllowWhileIdle,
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
