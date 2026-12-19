/// مادة بمعامل ونقطة (من 20).
class Subject {
  Subject(this.name, this.coef, {this.note, this.bonusOnly = false, this.optional = false, this.enabled = true});
  String name;
  double coef;
  double? note;

  /// مادة بلا معامل: تُحسب النقاط فوق 10 فقط (مثل التربية التشكيلية والموسيقية في البيام).
  final bool bonusOnly;

  /// مادة اختيارية (مثل الأمازيغية) يفعّلها التلميذ إن كان يدرسها.
  final bool optional;
  bool enabled;

  Map<String, dynamic> toJson() => {'n': name, 'c': coef, 'v': note, 'b': bonusOnly, 'o': optional, 'e': enabled};
  static Subject fromJson(Map<String, dynamic> j) => Subject(
        j['n'] as String? ?? '',
        (j['c'] as num?)?.toDouble() ?? 1,
        note: (j['v'] as num?)?.toDouble(),
        bonusOnly: j['b'] as bool? ?? false,
        optional: j['o'] as bool? ?? false,
        enabled: j['e'] as bool? ?? true,
      );
}

class AverageResult {
  const AverageResult(this.average, this.coefTotal, this.missing);
  final double? average;
  final double coefTotal;

  /// عدد المواد التي لم تُكتب نقطتها بعد.
  final int missing;
}

/// المعدل الموزون من 20.
AverageResult weightedAverage(List<Subject> subjects) {
  var sum = 0.0, coefs = 0.0, bonus = 0.0;
  var missing = 0;
  for (final s in subjects) {
    if (!s.enabled) continue;
    if (s.bonusOnly) {
      if (s.note != null && s.note! > 10) bonus += s.note! - 10;
      continue;
    }
    if (s.note == null) {
      missing++;
      continue;
    }
    sum += s.note! * s.coef;
    coefs += s.coef;
  }
  if (coefs == 0) return AverageResult(null, 0, missing);
  return AverageResult((sum + bonus) / coefs, coefs, missing);
}

String mention(double avg) {
  if (avg >= 18) return 'ممتاز';
  if (avg >= 16) return 'جيد جدًا';
  if (avg >= 14) return 'جيد';
  if (avg >= 12) return 'قريب من الجيد';
  if (avg >= 10) return 'مقبول';
  return 'دون المعدل';
}

/// شعب البكالوريا في الجزائر ومعاملاتها حسب القرار 186 لسنة 2006
/// (بعد إلغاء القرار 20 بالقرار 36 المؤرخ في 9 سبتمبر 2026).
class Stream {
  const Stream(this.id, this.name, this.subjects);
  final String id;
  final String name;
  final List<(String, double)> subjects;
}

const bacStreams = <Stream>[
  Stream('sci', 'علوم تجريبية', [
    ('علوم الطبيعة والحياة', 6),
    ('العلوم الفيزيائية', 5),
    ('الرياضيات', 5),
    ('اللغة العربية', 3),
    ('اللغة الفرنسية', 2),
    ('اللغة الإنجليزية', 2),
    ('التاريخ والجغرافيا', 2),
    ('الفلسفة', 2),
    ('العلوم الإسلامية', 2),
    ('التربية البدنية', 1),
  ]),
  Stream('math', 'رياضيات', [
    ('الرياضيات', 7),
    ('العلوم الفيزيائية', 6),
    ('علوم الطبيعة والحياة', 2),
    ('اللغة العربية', 3),
    ('اللغة الفرنسية', 2),
    ('اللغة الإنجليزية', 2),
    ('التاريخ والجغرافيا', 2),
    ('الفلسفة', 2),
    ('العلوم الإسلامية', 2),
    ('التربية البدنية', 1),
  ]),
  Stream('tech', 'تقني رياضي', [
    ('التكنولوجيا', 7),
    ('الرياضيات', 6),
    ('العلوم الفيزيائية', 6),
    ('اللغة العربية', 3),
    ('اللغة الفرنسية', 2),
    ('اللغة الإنجليزية', 2),
    ('التاريخ والجغرافيا', 2),
    ('الفلسفة', 2),
    ('العلوم الإسلامية', 2),
    ('التربية البدنية', 1),
  ]),
  Stream('eco', 'تسيير واقتصاد', [
    ('التسيير المحاسبي والمالي', 6),
    ('الاقتصاد والمناجمنت', 5),
    ('الرياضيات', 5),
    ('التاريخ والجغرافيا', 4),
    ('اللغة العربية', 3),
    ('القانون', 2),
    ('اللغة الفرنسية', 2),
    ('اللغة الإنجليزية', 2),
    ('الفلسفة', 2),
    ('العلوم الإسلامية', 2),
    ('التربية البدنية', 1),
  ]),
  Stream('lit', 'آداب وفلسفة', [
    ('اللغة العربية وآدابها', 6),
    ('الفلسفة', 6),
    ('التاريخ والجغرافيا', 4),
    ('اللغة الفرنسية', 3),
    ('اللغة الإنجليزية', 3),
    ('الرياضيات', 2),
    ('العلوم الإسلامية', 2),
    ('التربية البدنية', 1),
  ]),
  Stream('lang', 'لغات أجنبية', [
    ('اللغة العربية وآدابها', 5),
    ('اللغة الفرنسية', 5),
    ('اللغة الإنجليزية', 5),
    ('اللغة الأجنبية الثالثة', 4),
    ('التاريخ والجغرافيا', 2),
    ('الفلسفة', 2),
    ('الرياضيات', 2),
    ('العلوم الإسلامية', 2),
    ('التربية البدنية', 1),
  ]),
];

List<Subject> bacSubjects(Stream s) => [
      for (final x in s.subjects) Subject(x.$1, x.$2),
      Subject('اللغة الأمازيغية (اختيارية)', 2, optional: true, enabled: false),
    ];

/// مواد شهادة التعليم المتوسط (مجموع المعاملات 25).
List<Subject> bemSubjects() => [
      Subject('اللغة العربية', 5),
      Subject('الرياضيات', 4),
      Subject('اللغة الفرنسية', 3),
      Subject('التاريخ والجغرافيا', 3),
      Subject('اللغة الإنجليزية', 2),
      Subject('التربية الإسلامية', 2),
      Subject('علوم الطبيعة والحياة', 2),
      Subject('العلوم الفيزيائية والتكنولوجيا', 2),
      Subject('التربية المدنية', 1),
      Subject('التربية البدنية', 1),
      Subject('اللغة الأمازيغية (اختيارية)', 2, optional: true, enabled: false),
      Subject('التربية التشكيلية', 0, bonusOnly: true),
      Subject('التربية الموسيقية', 0, bonusOnly: true),
    ];

/// معدل الانتقال إلى الثانوي: إن لم ينجح في الشهادة، (معدل الشهادة + المعدل السنوي) / 2.
({bool passedBem, double? rescue, bool moves}) bemTransfer(double bem, double? annual) {
  if (bem >= 10) return (passedBem: true, rescue: null, moves: true);
  if (annual == null) return (passedBem: false, rescue: null, moves: false);
  final r = (bem + annual) / 2;
  return (passedBem: false, rescue: r, moves: r >= 10);
}

/// المعدل الجامعي GPA.
class Course {
  Course({this.name = '', this.hours = 3, this.grade = 'A'});
  String name;
  double hours;
  String grade;

  Map<String, dynamic> toJson() => {'n': name, 'h': hours, 'g': grade};
  static Course fromJson(Map<String, dynamic> j) =>
      Course(name: j['n'] as String? ?? '', hours: (j['h'] as num?)?.toDouble() ?? 3, grade: j['g'] as String? ?? 'A');
}

/// سلم الدرجات في الجامعات السعودية.
const gradeScale = <(String, String, double, double)>[
  // (الرمز، المدى من 100، نقاط نظام 5، نقاط نظام 4)
  ('A+', '95-100', 5.0, 4.0),
  ('A', '90-94', 4.75, 3.75),
  ('B+', '85-89', 4.5, 3.5),
  ('B', '80-84', 4.0, 3.0),
  ('C+', '75-79', 3.5, 2.5),
  ('C', '70-74', 3.0, 2.0),
  ('D+', '65-69', 2.5, 1.5),
  ('D', '60-64', 2.0, 1.0),
  ('F', 'أقل من 60', 1.0, 0.0),
];

double gradePoints(String g, {required bool five}) {
  final x = gradeScale.firstWhere((e) => e.$1 == g, orElse: () => gradeScale.last);
  return five ? x.$3 : x.$4;
}

/// يرجع المعدل الفصلي، والتراكمي إن أُعطي المعدل والساعات السابقة.
({double? term, double? cumulative, double hours}) gpa(List<Course> courses, {required bool five, double? prevGpa, double prevHours = 0}) {
  var pts = 0.0, hrs = 0.0;
  for (final c in courses) {
    if (c.hours <= 0) continue;
    pts += gradePoints(c.grade, five: five) * c.hours;
    hrs += c.hours;
  }
  final term = hrs == 0 ? null : pts / hrs;
  double? cum;
  if (prevGpa != null && prevHours > 0) {
    final total = hrs + prevHours;
    cum = total == 0 ? null : (pts + prevGpa * prevHours) / total;
  }
  return (term: term, cumulative: cum ?? term, hours: hrs);
}

String gpaRating(double g, {required bool five}) {
  if (five) {
    if (g >= 4.5) return 'ممتاز';
    if (g >= 3.75) return 'جيد جدًا';
    if (g >= 2.75) return 'جيد';
    if (g >= 2.0) return 'مقبول';
    return 'إنذار أكاديمي';
  }
  if (g >= 3.5) return 'ممتاز';
  if (g >= 2.75) return 'جيد جدًا';
  if (g >= 1.75) return 'جيد';
  if (g >= 1.0) return 'مقبول';
  return 'إنذار أكاديمي';
}

/// معدل المادة الفصلي في الجزائر (الطريقة الشائعة): (التقويم + معدل الفروض + 2×الاختبار) / 4.
double subjectTermAverage({required double evaluation, required List<double> tests, required double exam}) {
  final t = tests.isEmpty ? evaluation : tests.reduce((a, b) => a + b) / tests.length;
  return (evaluation + t + exam * 2) / 4;
}

String fmt2(double v) {
  final s = v.toStringAsFixed(2);
  return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
}
