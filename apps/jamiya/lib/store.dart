import 'package:app_core/app_core.dart';

import 'models.dart';

class JamiyaStore {
  JamiyaStore(this._s);
  final LocalStore _s;

  List<Jamiya> load() => [for (final m in _s.readList('jamiyas')) Jamiya.fromJson(m)];
  Future<void> save(List<Jamiya> list) => _s.writeList('jamiyas', [for (final j in list) j.toJson()]);
}

/// يجدول تذكير يوم الاستلام القادم لكل جمعية (الساعة 10 صباحًا)، ويلغي ما عداه.
Future<void> scheduleReminders(List<Jamiya> list, {DateTime? now}) async {
  final n = now ?? DateTime.now();
  for (final j in list) {
    for (var k = 0; k < j.months; k++) {
      await Reminders.instance.cancel(Reminders.idFor('${j.id}:$k'));
    }
    if (!j.remind) continue;
    final k = j.currentMonth(n);
    if (k >= j.months) continue;
    final d = j.dateOf(k);
    await Reminders.instance.schedule(
      id: Reminders.idFor('${j.id}:$k'),
      title: 'جمعية ${j.name}: يوم الاستلام',
      body: 'دور ${j.members[k]} يستلم اليوم ${Fmt.money(j.pot, j.currency)}. تأكد من دفع الجميع.',
      at: DateTime(d.year, d.month, d.day, 10),
    );
  }
}
