import 'package:hijri/hijri_calendar.dart';

const hijriMonths = [
  'محرّم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة',
  'رجب', 'شعبان', 'رمضان', 'شوّال', 'ذو القعدة', 'ذو الحجة',
];

const gregMonths = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

const weekDays = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

/// المدى الذي يغطيه تقويم أم القرى في المكتبة.
const minHijriYear = 1356;
const maxHijriYear = 1500;

class HDate {
  const HDate(this.year, this.month, this.day);
  final int year, month, day;

  @override
  bool operator ==(Object other) => other is HDate && other.year == year && other.month == month && other.day == day;
  @override
  int get hashCode => Object.hash(year, month, day);
  @override
  String toString() => '$day ${hijriMonths[month - 1]} $year هـ';
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

HDate toHijri(DateTime d) {
  final h = HijriCalendar.fromDate(dateOnly(d));
  return HDate(h.hYear, h.hMonth, h.hDay);
}

DateTime toGregorian(HDate h) => dateOnly(HijriCalendar().hijriToGregorian(h.year, h.month, h.day));

int hijriMonthDays(int year, int month) => HijriCalendar().getDaysInMonth(year, month);

String gregText(DateTime d) => '${d.day} ${gregMonths[d.month - 1]} ${d.year}';

String dayName(DateTime d) => weekDays[d.weekday - 1];

/// فرق بالسنوات والشهور والأيام بالتقويم الميلادي.
(int, int, int) gregAge(DateTime birth, DateTime today) {
  final b = dateOnly(birth), t = dateOnly(today);
  var months = (t.year - b.year) * 12 + t.month - b.month;
  if (t.day < b.day) months--;
  if (months < 0) return (0, 0, 0);
  final ty = b.year + (b.month - 1 + months) ~/ 12;
  final tm = (b.month - 1 + months) % 12 + 1;
  final last = DateTime(ty, tm + 1, 0).day;
  final anchor = DateTime(ty, tm, b.day > last ? last : b.day);
  return (months ~/ 12, months % 12, daysBetween(anchor, t));
}

/// فرق بالسنوات والشهور والأيام بالتقويم الهجري.
(int, int, int) hijriAge(DateTime birth, DateTime today) {
  final b = toHijri(birth), t = toHijri(today);
  var months = (t.year - b.year) * 12 + t.month - b.month;
  if (t.day < b.day) months--;
  if (months < 0) return (0, 0, 0);
  final ty = b.year + (b.month - 1 + months) ~/ 12;
  final tm = (b.month - 1 + months) % 12 + 1;
  final last = hijriMonthDays(ty, tm);
  final anchor = toGregorian(HDate(ty, tm, b.day > last ? last : b.day));
  return (months ~/ 12, months % 12, daysBetween(anchor, today));
}

int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// عيد الميلاد القادم (29 فبراير يُحتفل به 28 في السنوات البسيطة).
DateTime nextBirthday(DateTime birth, DateTime today) {
  final t = dateOnly(today);
  DateTime on(int year) {
    final last = DateTime(year, birth.month + 1, 0).day;
    return DateTime(year, birth.month, birth.day > last ? last : birth.day);
  }

  final thisYear = on(t.year);
  return thisYear.isBefore(t) ? on(t.year + 1) : thisYear;
}

class Occasion {
  const Occasion(this.name, this.date, this.hijri);
  final String name;
  final DateTime date;
  final HDate hijri;
}

/// المناسبات القادمة خلال سنة هجرية تقريبًا، الأقرب أولًا.
List<Occasion> upcoming(DateTime today) {
  final t = dateOnly(today);
  final h = toHijri(t);
  const defs = [
    ('رأس السنة الهجرية', 1, 1),
    ('يوم عاشوراء', 1, 10),
    ('بداية رمضان', 9, 1),
    ('عيد الفطر', 10, 1),
    ('يوم عرفة', 12, 9),
    ('عيد الأضحى', 12, 10),
  ];
  final out = <Occasion>[];
  for (final (name, m, d) in defs) {
    for (final y in [h.year, h.year + 1]) {
      if (y > maxHijriYear) continue;
      final hd = HDate(y, m, d);
      final g = toGregorian(hd);
      if (!g.isBefore(t)) {
        out.add(Occasion(name, g, hd));
        break;
      }
    }
  }
  out.sort((a, b) => a.date.compareTo(b.date));
  return out;
}
