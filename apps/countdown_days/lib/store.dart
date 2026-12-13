import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

import 'events.dart';

class EventStore {
  EventStore(this._s);
  final LocalStore _s;

  static const _key = 'events';
  static const _pinnedKey = 'widget_event';
  static const androidWidget = 'com.bilalapps.countdown_days.CountdownWidgetProvider';

  /// أول تشغيل: نضيف رمضان والعيدين والراتب كبداية.
  List<CountdownEvent> load() {
    if (!_s.getBool('seeded')) {
      final seed = builtInEvents()
          .where((e) => ['ramadan', 'fitr', 'adha', 'salary'].contains(e.id))
          .toList();
      _s.setBool('seeded', true);
      _s.writeList(_key, seed.map((e) => e.toJson()).toList());
      _s.setString(_pinnedKey, 'ramadan');
      return seed;
    }
    final out = <CountdownEvent>[];
    for (final j in _s.readList(_key)) {
      try {
        out.add(CountdownEvent.fromJson(j));
      } catch (_) {}
    }
    return out;
  }

  Future<void> save(List<CountdownEvent> events) =>
      _s.writeList(_key, events.map((e) => e.toJson()).toList());

  String? get pinnedId => _s.getString(_pinnedKey);
  Future<void> setPinned(String id) => _s.setString(_pinnedKey, id);

  /// يرسل المناسبة المثبتة إلى ويدجت الشاشة الرئيسية.
  Future<void> syncWidget(List<CountdownEvent> events) async {
    final pinned = events.where((e) => e.id == pinnedId).firstOrNull ??
        (events.isEmpty ? null : events.first);
    final next = pinned?.next(DateTime.now());
    try {
      await HomeWidget.saveWidgetData<String>('title', pinned?.title ?? 'أضف مناسبة');
      await HomeWidget.saveWidgetData<String>(
          'target', next == null ? '' : '${DateTime(next.year, next.month, next.day).millisecondsSinceEpoch}');
      await HomeWidget.updateWidget(qualifiedAndroidName: androidWidget);
    } on MissingPluginException {
      // في الاختبارات لا يوجد ويدجت.
    } on PlatformException {
      // لا يوجد ويدجت مضاف على الشاشة بعد.
    }
  }
}
