import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import 'shifts.dart';

class ShiftStore {
  ShiftStore(this._s) : schedule = Schedule.fromJson(_s.readMap('schedule') ?? const {});
  final LocalStore _s;
  Schedule schedule;

  bool get isSetUp => _s.readMap('schedule') != null;

  Future<void> save({bool reschedule = true}) async {
    await _s.writeMap('schedule', schedule.toJson());
    if (reschedule) {
      await syncReminders();
      await syncWidget();
    }
  }

  /// يجدول تذكيرًا قبل كل وردية في الأسابيع الثلاثة القادمة.
  Future<void> syncReminders() async {
    if (kIsWeb) return;
    try {
      final old = _s.readList('reminder_ids');
      for (final m in old) {
        await Reminders.instance.cancel((m['id'] as num).toInt());
      }
      final ids = <Map<String, dynamic>>[];
      final s = schedule;
      if (s.remind) {
        final today = dateOnly(DateTime.now());
        for (var i = 0; i < 21; i++) {
          final day = today.add(Duration(days: i));
          final at = s.startAt(day);
          if (at == null) continue;
          final when = at.subtract(Duration(minutes: s.remindMinutes));
          if (!when.isAfter(DateTime.now())) continue;
          final id = Reminders.idFor('shift-${ymd(day)}');
          final t = s.on(day);
          await Reminders.instance.schedule(
            id: id,
            title: 'دوام ${t.label} الساعة ${s.timeOf(t)}',
            body: s.notes[ymd(day)] ?? 'يبدأ دوامك بعد ${_before(s.remindMinutes)}.',
            at: when,
          );
          ids.add({'id': id});
        }
      }
      await _s.writeList('reminder_ids', ids);
    } catch (_) {
      // التذكير إضافة، والتقويم يعمل بدونه.
    }
  }

  static String _before(int m) => m >= 60 && m % 60 == 0 ? '${m ~/ 60} ساعة' : '$m دقيقة';

  /// يرسل الأيام القادمة إلى ودجت الشاشة الرئيسية، فيختار الودجت يومه بنفسه.
  Future<void> syncWidget() async {
    if (kIsWeb) return;
    try {
      final s = schedule;
      final today = dateOnly(DateTime.now());
      final rows = [
        for (var i = -1; i < 60; i++)
          () {
            final d = today.add(Duration(days: i));
            final t = s.on(d);
            return {
              'd': ymd(d),
              'l': t.label,
              'x': t.letter,
              'h': s.timeOf(t),
              'c': '#${t.color.toARGB32().toRadixString(16).padLeft(8, '0')}',
            };
          }(),
      ];
      await HomeWidget.saveWidgetData<String>('days', jsonEncode(rows));
      await HomeWidget.updateWidget(qualifiedAndroidName: 'com.bilalapps.shift_calendar.ShiftWidget');
    } catch (_) {
      // الودجت غير مضاف، لا مشكلة.
    }
  }
}
