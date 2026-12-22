/// عدّ الركعات: سجدتان = ركعة.
library;

class Prayer {
  const Prayer(this.id, this.name, this.rakat);
  final String id;
  final String name;
  final int rakat;
}

const prayers = <Prayer>[
  Prayer('fajr', 'الفجر', 2),
  Prayer('dhuhr', 'الظهر', 4),
  Prayer('asr', 'العصر', 4),
  Prayer('maghrib', 'المغرب', 3),
  Prayer('isha', 'العشاء', 4),
  Prayer('two', 'سنة أو نافلة', 2),
  Prayer('witr', 'الوتر', 1),
];

/// حالة الصلاة: عدد السجدات منذ البداية.
class PrayerCount {
  PrayerCount(this.rakat);
  final int rakat;
  int sujood = 0;

  /// الركعة الحالية (من 1)، أو rakat+1 بعد الانتهاء.
  int get current => sujood ~/ 2 + 1;

  /// السجدة داخل الركعة الحالية: 0 أو 1.
  int get inRakah => sujood % 2;

  int get completedRakat => sujood ~/ 2;
  bool get done => completedRakat >= rakat;

  /// جلسة التشهد الأول: بعد الركعة الثانية في صلاة من 3 أو 4.
  bool get firstTashahhud => rakat >= 3 && sujood == 4;

  /// ما يجب أن تعرفه بعد آخر سجدة.
  String get hint {
    if (done) return 'أكملت $rakat ${rakat == 1 ? 'ركعة' : 'ركعات'}: التشهد الأخير ثم التسليم';
    if (firstTashahhud) return 'التشهد الأول ثم تقوم للثالثة';
    if (inRakah == 1) return 'السجدة الثانية';
    if (sujood == 0) return 'المس الشاشة عند كل سجدة';
    return 'قُم للركعة $current';
  }

  /// سجدة جديدة. يرجع true إن اكتملت بها ركعة.
  bool add() {
    if (done) return false;
    sujood++;
    return sujood.isEven;
  }

  void undo() {
    if (sujood > 0) sujood--;
  }
}
