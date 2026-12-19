import 'dart:math' as math;

/// طرق الحساب المعروفة. isha بالدقائق بعد المغرب إذا كان ishaMinutes غير صفر.
class CalcMethod {
  const CalcMethod(this.id, this.ar, this.en, this.fajr, {this.isha = 0, this.ishaMinutes = 0, this.ramadanIshaMinutes = 0});
  final String id;
  final String ar;
  final String en;
  final double fajr;
  final double isha;
  final int ishaMinutes;

  /// أم القرى: العشاء بعد المغرب بساعتين في رمضان.
  final int ramadanIshaMinutes;
}

const methods = <CalcMethod>[
  CalcMethod('umm_alqura', 'أم القرى (السعودية)', 'Umm al-Qura (Saudi Arabia)', 18.5, ishaMinutes: 90, ramadanIshaMinutes: 120),
  CalcMethod('algeria', 'وزارة الشؤون الدينية (الجزائر)', 'Algeria', 18, isha: 17),
  CalcMethod('egypt', 'الهيئة المصرية العامة للمساحة', 'Egyptian Authority', 19.5, isha: 17.5),
  CalcMethod('mwl', 'رابطة العالم الإسلامي', 'Muslim World League', 18, isha: 17),
  CalcMethod('morocco', 'وزارة الأوقاف (المغرب)', 'Morocco', 19, isha: 17),
  CalcMethod('tunisia', 'تونس', 'Tunisia', 18, isha: 18),
  CalcMethod('kuwait', 'الكويت', 'Kuwait', 18, isha: 17.5),
  CalcMethod('qatar', 'قطر', 'Qatar', 18, ishaMinutes: 90),
  CalcMethod('dubai', 'الإمارات', 'UAE', 18.2, isha: 18.2),
  CalcMethod('karachi', 'جامعة العلوم الإسلامية (كراتشي)', 'Karachi', 18, isha: 18),
  CalcMethod('isna', 'أمريكا الشمالية (ISNA)', 'ISNA', 15, isha: 15),
];

CalcMethod methodById(String id) => methods.firstWhere((m) => m.id == id, orElse: () => methods[3]);

/// أوقات يوم واحد بتوقيت المكان (ساعة الحائط هناك).
class DayTimes {
  const DayTimes({
    required this.date,
    required this.imsak,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });
  final DateTime date;
  final DateTime imsak;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  List<(String, String, DateTime)> get all => [
        ('imsak', 'الإمساك', imsak),
        ('fajr', 'الفجر', fajr),
        ('sunrise', 'الشروق', sunrise),
        ('dhuhr', 'الظهر', dhuhr),
        ('asr', 'العصر', asr),
        ('maghrib', 'المغرب', maghrib),
        ('isha', 'العشاء', isha),
      ];
}

/// إعدادات الحساب.
class CalcSettings {
  const CalcSettings({
    required this.method,
    this.hanafiAsr = false,
    this.imsakMinutes = 10,
    this.fajrAdjust = 0,
    this.maghribAdjust = 0,
    this.ramadan = false,
  });
  final CalcMethod method;
  final bool hanafiAsr;

  /// الإمساك قبل الفجر بكم دقيقة.
  final int imsakMinutes;

  /// تعديل يدوي بالدقائق ليتطابق مع إمساكية البلد الرسمية.
  final int fajrAdjust;
  final int maghribAdjust;
  final bool ramadan;
}

double _dtr(double d) => d * math.pi / 180;
double _rtd(double r) => r * 180 / math.pi;
double _sin(double d) => math.sin(_dtr(d));
double _cos(double d) => math.cos(_dtr(d));
double _tan(double d) => math.tan(_dtr(d));
double _arcsin(double x) => _rtd(math.asin(x));
double _arccos(double x) => _rtd(math.acos(x));
double _arctan2(double y, double x) => _rtd(math.atan2(y, x));
double _arccot(double x) => _rtd(math.atan(1 / x));
double _fix(double a, double b) {
  final r = a - b * (a / b).floor();
  return r < 0 ? r + b : r;
}

double _julian(int y, int m, int d) {
  if (m <= 2) {
    y -= 1;
    m += 12;
  }
  final a = (y / 100).floor();
  final b = 2 - a + (a / 4).floor();
  return (365.25 * (y + 4716)).floor() + (30.6001 * (m + 1)).floor() + d + b - 1524.5;
}

/// حساب فلكي لأوقات الصلاة (نفس طريقة praytimes.org)، بلا إنترنت.
class PrayerCalc {
  PrayerCalc({required this.lat, required this.lng, required this.utcOffset, required this.settings});
  final double lat;
  final double lng;

  /// فرق التوقيت عن UTC بالساعات.
  final double utcOffset;
  final CalcSettings settings;

  late double _jd;

  (double, double) _sun(double jd) {
    final d = jd - 2451545.0;
    final g = _fix(357.529 + 0.98560028 * d, 360);
    final q = _fix(280.459 + 0.98564736 * d, 360);
    final l = _fix(q + 1.915 * _sin(g) + 0.020 * _sin(2 * g), 360);
    final e = 23.439 - 0.00000036 * d;
    final ra = _arctan2(_cos(e) * _sin(l), _cos(l)) / 15;
    final eqt = q / 15 - _fix(ra, 24);
    final decl = _arcsin(_sin(e) * _sin(l));
    return (decl, eqt);
  }

  double _midDay(double t) {
    final eqt = _sun(_jd + t).$2;
    return _fix(12 - eqt, 24);
  }

  double _angleTime(double angle, double t, {bool ccw = false}) {
    final decl = _sun(_jd + t).$1;
    final noon = _midDay(t);
    final x = (-_sin(angle) - _sin(decl) * _sin(lat)) / (_cos(decl) * _cos(lat));
    final tt = _arccos(x.clamp(-1.0, 1.0)) / 15;
    return noon + (ccw ? -tt : tt);
  }

  double _asr(double factor, double t) {
    final decl = _sun(_jd + t).$1;
    final angle = -_arccot(factor + _tan((lat - decl).abs()));
    return _angleTime(angle, t);
  }

  DayTimes forDate(DateTime date) {
    _jd = _julian(date.year, date.month, date.day) - lng / (15 * 24);
    final m = settings.method;
    var fajr = 5.0, sunrise = 6.0, dhuhr = 12.0, asr = 13.0, sunset = 18.0, isha = 18.0;
    for (var i = 0; i < 2; i++) {
      fajr = _angleTime(m.fajr, fajr / 24, ccw: true);
      sunrise = _angleTime(0.833, sunrise / 24, ccw: true);
      dhuhr = _midDay(dhuhr / 24);
      asr = _asr(settings.hanafiAsr ? 2 : 1, asr / 24);
      sunset = _angleTime(0.833, sunset / 24);
      isha = m.isha > 0 ? _angleTime(m.isha, isha / 24) : isha;
    }
    final shift = utcOffset - lng / 15;
    DateTime at(double h, [int addMinutes = 0]) {
      final mins = ((h + shift) * 60).round() + addMinutes;
      return DateTime(date.year, date.month, date.day).add(Duration(minutes: mins));
    }

    final fajrT = at(fajr, settings.fajrAdjust);
    final maghribT = at(sunset, settings.maghribAdjust);
    final ishaMinutes = settings.ramadan && m.ramadanIshaMinutes > 0 ? m.ramadanIshaMinutes : m.ishaMinutes;
    return DayTimes(
      date: DateTime(date.year, date.month, date.day),
      imsak: fajrT.subtract(Duration(minutes: settings.imsakMinutes)),
      fajr: fajrT,
      sunrise: at(sunrise),
      dhuhr: at(dhuhr, 1),
      asr: at(asr),
      maghrib: maghribT,
      isha: ishaMinutes > 0 ? maghribT.add(Duration(minutes: ishaMinutes)) : at(isha),
    );
  }
}
