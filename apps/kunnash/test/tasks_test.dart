import 'package:flutter_test/flutter_test.dart';
import 'package:kunnash/data/tasks.dart';

void main() {
  test('مهمة لمرة واحدة تظهر في يومها فقط', () {
    final t = TaskItem(id: '1', title: 'البنك', start: DateTime(2027, 1, 5));
    expect(t.occursOn(DateTime(2027, 1, 5)), isTrue);
    expect(t.occursOn(DateTime(2027, 1, 6)), isFalse);
    expect(t.upcoming(DateTime(2027, 1, 1)), [DateTime(2027, 1, 5)]);
    expect(t.upcoming(DateTime(2027, 1, 6)), isEmpty);
  });

  test('يومي وكل يومين وأسبوعي', () {
    final d = TaskItem(id: '1', title: 'رياضة', start: DateTime(2027, 1, 1), repeat: TaskRepeat.daily);
    expect(d.occursOn(DateTime(2027, 3, 17)), isTrue);
    expect(d.occursOn(DateTime(2026, 12, 31)), isFalse);
    final d2 = TaskItem(id: '2', title: 'سقي', start: DateTime(2027, 1, 1), repeat: TaskRepeat.daily, every: 2);
    expect(d2.occursOn(DateTime(2027, 1, 3)), isTrue);
    expect(d2.occursOn(DateTime(2027, 1, 4)), isFalse);
    final w = TaskItem(id: '3', title: 'سوق', start: DateTime(2027, 1, 2), repeat: TaskRepeat.weekly);
    expect(w.upcoming(DateTime(2027, 1, 1), limit: 3), [DateTime(2027, 1, 2), DateTime(2027, 1, 9), DateTime(2027, 1, 16)]);
    // يعبر تغيير التوقيت الصيفي دون خطأ في الأيام
    expect(w.occursOn(DateTime(2027, 3, 27)), isTrue);
  });

  test('كل 6 أشهر، ويوم 31 يصير آخر يوم في الشهر القصير', () {
    final m = TaskItem(id: '1', title: 'فحص', start: DateTime(2027, 1, 31), repeat: TaskRepeat.monthly, every: 6);
    expect(m.upcoming(DateTime(2027, 1, 1), limit: 3), [DateTime(2027, 1, 31), DateTime(2027, 7, 31), DateTime(2028, 1, 31)]);
    final m1 = TaskItem(id: '2', title: 'إيجار', start: DateTime(2027, 1, 31), repeat: TaskRepeat.monthly);
    expect(m1.occursOn(DateTime(2027, 2, 28)), isTrue);
    expect(m1.occursOn(DateTime(2027, 2, 27)), isFalse);
    expect(m1.occursOn(DateTime(2027, 4, 30)), isTrue);
  });

  test('الحالة لكل يوم: انتهت، لم أنجزها، ثم الإلغاء؛ والحفظ والقراءة', () {
    final t = TaskItem(id: '1', title: 'قراءة', start: DateTime(2027, 1, 1), repeat: TaskRepeat.daily, remind: true, timeMin: 20 * 60 + 30, category: 'study');
    t.mark(DateTime(2027, 1, 2), TaskState.done);
    t.mark(DateTime(2027, 1, 3), TaskState.missed);
    expect(t.stateOn(DateTime(2027, 1, 2)), TaskState.done);
    expect(t.stateOn(DateTime(2027, 1, 3)), TaskState.missed);
    expect(t.stateOn(DateTime(2027, 1, 4)), TaskState.pending);
    final back = TaskItem.fromJson(t.toJson());
    expect(back.stateOn(DateTime(2027, 1, 3)), TaskState.missed);
    expect(back.timeLabel(), '20:30');
    expect(back.repeat, TaskRepeat.daily);
    back.mark(DateTime(2027, 1, 3), TaskState.pending);
    expect(back.marks.containsKey('2027-01-03'), isFalse);
    final day = DayTasks(DateTime(2027, 1, 2), [t, TaskItem(id: '2', title: 'x', start: DateTime(2027, 1, 2))]);
    expect(day.total, 2);
    expect(day.done, 1);
    expect(day.pending, 1);
  });
}
