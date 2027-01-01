import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

/// فئات المهام الثابتة، لكل فئة لون وأيقونة.
class TaskCat {
  const TaskCat(this.key, this.ar, this.en, this.color, this.icon);
  final String key, ar, en;
  final Color color;
  final IconData icon;
  String get label => tr(ar, en);

  static const all = [
    TaskCat('personal', 'شخصي', 'Personal', Color(0xFF7950F2), Icons.person_rounded),
    TaskCat('work', 'عمل', 'Work', Color(0xFF1C7ED6), Icons.work_rounded),
    TaskCat('home', 'بيت', 'Home', Color(0xFFF76707), Icons.home_rounded),
    TaskCat('study', 'دراسة', 'Study', Color(0xFF0CA678), Icons.menu_book_rounded),
    TaskCat('health', 'صحة', 'Health', Color(0xFFE03131), Icons.favorite_rounded),
    TaskCat('other', 'أخرى', 'Other', Color(0xFF868E96), Icons.label_rounded),
  ];

  static TaskCat of(String key) => all.firstWhere((c) => c.key == key, orElse: () => all.last);
}

/// تكرار المهمة.
enum TaskRepeat { none, daily, weekly, monthly }

enum TaskState { pending, done, missed }

/// مهمة: مرة واحدة أو متكررة. حالة كل يوم (انتهت / لم أنجزها) تُحفظ على حدة.
class TaskItem {
  TaskItem({
    required this.id,
    required this.title,
    required this.start,
    this.note = '',
    this.category = 'personal',
    this.repeat = TaskRepeat.none,
    this.every = 1,
    this.remind = false,
    this.timeMin = 9 * 60,
    Map<String, String>? marks,
  }) : marks = marks ?? {};

  final String id;
  String title;
  String note;
  String category;

  /// أول يوم للمهمة (بلا وقت).
  DateTime start;
  TaskRepeat repeat;

  /// كل كم يوم/أسبوع/شهر (مثل كل 6 أشهر).
  int every;
  bool remind;

  /// ساعة التذكير بالدقائق منذ منتصف الليل.
  int timeMin;

  /// حالة كل يوم: مفتاح اليوم yyyy-mm-dd -> done أو missed.
  final Map<String, String> marks;

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// يوم الشهر الفعلي (31 تصبح آخر يوم في الأشهر القصيرة).
  static int _dayIn(int year, int month, int want) {
    final last = DateTime(year, month + 1, 0).day;
    return want > last ? last : want;
  }

  bool occursOn(DateTime day) {
    final d = dateOnly(day), s = dateOnly(start);
    if (d.isBefore(s)) return false;
    final n = every < 1 ? 1 : every;
    switch (repeat) {
      case TaskRepeat.none:
        return d == s;
      case TaskRepeat.daily:
        return _daysBetween(s, d) % n == 0;
      case TaskRepeat.weekly:
        return _daysBetween(s, d) % (7 * n) == 0;
      case TaskRepeat.monthly:
        final months = (d.year - s.year) * 12 + d.month - s.month;
        if (months % n != 0) return false;
        return d.day == _dayIn(d.year, d.month, s.day);
    }
  }

  static int _daysBetween(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

  TaskState stateOn(DateTime day) => switch (marks[dayKey(day)]) {
        'done' => TaskState.done,
        'missed' => TaskState.missed,
        _ => TaskState.pending,
      };

  void mark(DateTime day, TaskState s) {
    final k = dayKey(day);
    if (s == TaskState.pending) {
      marks.remove(k);
    } else {
      marks[k] = s == TaskState.done ? 'done' : 'missed';
    }
  }

  /// المواعيد القادمة ابتداءً من [from] (شاملًا اليوم)، حتى [limit] موعدًا وخلال [days] يومًا.
  List<DateTime> upcoming(DateTime from, {int limit = 6, int days = 400}) {
    final out = <DateTime>[];
    final f = dateOnly(from);
    if (repeat == TaskRepeat.none) {
      if (!dateOnly(start).isBefore(f)) out.add(dateOnly(start));
      return out;
    }
    if (repeat == TaskRepeat.monthly) {
      final s = dateOnly(start);
      for (var k = 0; out.length < limit && k < 240; k += (every < 1 ? 1 : every)) {
        final y = s.year + (s.month - 1 + k) ~/ 12, m = (s.month - 1 + k) % 12 + 1;
        final d = DateTime(y, m, _dayIn(y, m, s.day));
        if (d.isBefore(f)) continue;
        if (d.difference(f).inDays > days) break;
        out.add(d);
      }
      return out;
    }
    for (var i = 0; i <= days && out.length < limit; i++) {
      final d = DateTime(f.year, f.month, f.day + i);
      if (occursOn(d)) out.add(d);
    }
    return out;
  }

  String repeatLabel() {
    final n = every < 1 ? 1 : every;
    return switch (repeat) {
      TaskRepeat.none => tr('مرة واحدة', 'Once'),
      TaskRepeat.daily => n == 1 ? tr('كل يوم', 'Every day') : tr('كل $n أيام', 'Every $n days'),
      TaskRepeat.weekly => n == 1 ? tr('كل أسبوع', 'Every week') : tr('كل $n أسابيع', 'Every $n weeks'),
      TaskRepeat.monthly => n == 1 ? tr('كل شهر', 'Every month') : tr('كل $n أشهر', 'Every $n months'),
    };
  }

  String timeLabel() => '${(timeMin ~/ 60).toString().padLeft(2, '0')}:${(timeMin % 60).toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'cat': category,
        'start': dayKey(start),
        'repeat': repeat.name,
        'every': every,
        'remind': remind,
        'time': timeMin,
        'marks': marks,
      };

  factory TaskItem.fromJson(Map<String, dynamic> j) => TaskItem(
        id: j['id'] as String,
        title: j['title'] as String,
        note: (j['note'] as String?) ?? '',
        category: (j['cat'] as String?) ?? 'other',
        start: DateTime.parse(j['start'] as String),
        repeat: TaskRepeat.values.firstWhere((r) => r.name == j['repeat'], orElse: () => TaskRepeat.none),
        every: ((j['every'] as num?) ?? 1).toInt().clamp(1, 60),
        remind: (j['remind'] as bool?) ?? false,
        timeMin: ((j['time'] as num?) ?? 540).toInt().clamp(0, 1439),
        marks: Map<String, String>.from((j['marks'] as Map?) ?? const {}),
      );
}

/// ملخص يوم: كم مهمة، كم انتهت، كم لم تُنجز.
class DayTasks {
  DayTasks(this.day, List<TaskItem> all) : items = all.where((t) => t.occursOn(day)).toList() {
    items.sort((a, b) {
      final sa = a.stateOn(day).index == 0 ? 0 : 1, sb = b.stateOn(day).index == 0 ? 0 : 1;
      if (sa != sb) return sa - sb; // المعلّقة أولًا
      if (a.remind != b.remind) return a.remind ? -1 : 1;
      return a.timeMin.compareTo(b.timeMin);
    });
  }
  final DateTime day;
  final List<TaskItem> items;
  int get total => items.length;
  int get done => items.where((t) => t.stateOn(day) == TaskState.done).length;
  int get missed => items.where((t) => t.stateOn(day) == TaskState.missed).length;
  int get pending => total - done - missed;
}
