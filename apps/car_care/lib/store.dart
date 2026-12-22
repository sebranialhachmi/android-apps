import 'package:app_core/app_core.dart';
import 'package:cloud_sync/cloud_sync.dart';
import 'package:flutter/foundation.dart';

import 'models.dart';

class CarStore {
  CarStore(this._s);
  final LocalStore _s;

  /// يزيد عند استرجاع نسخة من الحساب، لتعيد الصفحة قراءة السيارات.
  final ValueNotifier<int> revision = ValueNotifier(0);

  List<Car> load() => [for (final m in _s.readList('cars')) Car.fromJson(m)];

  Future<void> save(List<Car> cars) async {
    await _s.writeList('cars', [for (final c in cars) c.toJson()]);
    CloudSync.instance.changed();
  }

  Map<String, dynamic> exportMap() => {'v': 1, 'cars': _s.readList('cars')};

  Future<void> importMap(Map<String, dynamic> m) async {
    final cars = <Map<String, dynamic>>[];
    for (final e in (m['cars'] as List? ?? const [])) {
      try {
        cars.add(Car.fromJson(Map<String, dynamic>.from(e as Map)).toJson());
      } catch (_) {}
    }
    await _s.writeList('cars', cars);
    await scheduleReminders(load());
    revision.value++;
  }
}

/// تذكير لكل بند له تاريخ: قبل الموعد بعدد الأيام المختار الساعة 10 صباحًا،
/// وإذا فات ذلك اليوم فيوم الموعد نفسه.
Future<void> scheduleReminders(List<Car> cars, {Set<String> removedIds = const {}}) async {
  for (final id in removedIds) {
    await Reminders.instance.cancel(Reminders.idFor(id));
  }
  final now = DateTime.now();
  for (final c in cars) {
    for (final i in c.items) {
      final rid = Reminders.idFor(i.id);
      await Reminders.instance.cancel(rid);
      final d = i.dueDate;
      if (d == null) continue;
      var at = DateTime(d.year, d.month, d.day - i.remindDays, 10);
      if (!at.isAfter(now)) at = DateTime(d.year, d.month, d.day, 10);
      await Reminders.instance.schedule(
        id: rid,
        title: '${c.name}: ${i.title}',
        body: 'الموعد ${Fmt.date(d)}. سجّله في التطبيق بعد إنجازه.',
        at: at,
      );
    }
  }
}
