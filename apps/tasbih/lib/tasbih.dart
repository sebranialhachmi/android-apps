/// الأذكار الجاهزة.
const defaultAdhkar = [
  'سبحان الله',
  'الحمد لله',
  'الله أكبر',
  'لا إله إلا الله',
  'أستغفر الله',
  'سبحان الله وبحمده',
  'سبحان الله العظيم',
  'لا حول ولا قوة إلا بالله',
  'اللهم صلِّ على محمد',
  'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير',
];

const targets = [33, 100, 1000, 0]; // 0 = بلا هدف

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// إحصاء الأيام: مفتاح اليوم ← العدد.
class DayStats {
  DayStats([Map<String, int>? days]) : days = {...?days};
  final Map<String, int> days;

  void add(DateTime at, [int n = 1]) {
    final k = dayKey(at);
    days[k] = (days[k] ?? 0) + n;
  }

  int on(DateTime d) => days[dayKey(d)] ?? 0;

  int get total => days.values.fold(0, (a, b) => a + b);

  /// آخر سبعة أيام، الأقدم أولًا.
  List<int> lastWeek(DateTime today) => [
        for (var i = 6; i >= 0; i--) on(DateTime(today.year, today.month, today.day - i)),
      ];

  /// عدد الأيام المتتالية حتى اليوم (أو حتى أمس إذا لم يُذكر اليوم بعد).
  int streak(DateTime today) {
    var d = DateTime(today.year, today.month, today.day);
    if (on(d) == 0) d = DateTime(d.year, d.month, d.day - 1);
    var n = 0;
    while (on(d) > 0) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return n;
  }

  Map<String, dynamic> toJson() => days;
  factory DayStats.fromJson(Map<String, dynamic> j) => DayStats(j.map((k, v) => MapEntry(k, (v as num).toInt())));
}

/// عند الضغط: يعيد العدّ الجديد وهل اكتمل الهدف الآن.
(int, bool) press(int count, int target) {
  final next = count + 1;
  final done = target > 0 && next % target == 0;
  return (next, done);
}
