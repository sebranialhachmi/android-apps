import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:hijri/hijri_calendar.dart';

import 'cities.dart';
import 'prayer.dart';

class Place {
  const Place({required this.name, required this.lat, required this.lng, required this.country, this.gps = false});
  final String name;
  final double lat;
  final double lng;
  final String country;
  final bool gps;

  Map<String, dynamic> toJson() => {'n': name, 'la': lat, 'lo': lng, 'c': country, 'g': gps};
  static Place fromJson(Map<String, dynamic> j) => Place(
        name: j['n'] as String? ?? '',
        lat: (j['la'] as num).toDouble(),
        lng: (j['lo'] as num).toDouble(),
        country: j['c'] as String? ?? '',
        gps: j['g'] as bool? ?? false,
      );
}

const kaabaLat = 21.422487;
const kaabaLng = 39.826206;

/// اتجاه القبلة بالدرجات من الشمال الجغرافي (مع عقارب الساعة).
double qiblaBearing(double lat, double lng) {
  double r(double d) => d * math.pi / 180;
  final dl = r(kaabaLng - lng);
  final y = math.sin(dl);
  final x = math.cos(r(lat)) * math.tan(r(kaabaLat)) - math.sin(r(lat)) * math.cos(dl);
  final b = math.atan2(y, x) * 180 / math.pi;
  return (b + 360) % 360;
}

/// المسافة إلى مكة بالكيلومتر.
double distanceToKaaba(double lat, double lng) {
  double r(double d) => d * math.pi / 180;
  final dl = r(kaabaLat - lat), dg = r(kaabaLng - lng);
  final h = math.pow(math.sin(dl / 2), 2) + math.cos(r(lat)) * math.cos(r(kaabaLat)) * math.pow(math.sin(dg / 2), 2);
  return 6371 * 2 * math.asin(math.sqrt(h));
}

/// الصلوات التي يمكن التنبيه لها.
const alertable = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
const prayerNames = {'fajr': 'الفجر', 'sunrise': 'الشروق', 'dhuhr': 'الظهر', 'asr': 'العصر', 'maghrib': 'المغرب', 'isha': 'العشاء'};

class AppState extends ChangeNotifier {
  AppState(this.store) {
    _load();
  }
  final LocalStore store;

  Place? place;
  String methodId = 'mwl';
  bool hanafi = false;
  bool use24h = false;
  int fajrAdjust = 0;
  int maghribAdjust = 0;
  Set<String> alerts = {};

  void _load() {
    final m = store.readMap('prefs') ?? {};
    final p = m['place'];
    place = p is Map ? Place.fromJson(Map<String, dynamic>.from(p)) : null;
    methodId = m['method'] as String? ?? 'mwl';
    hanafi = m['hanafi'] as bool? ?? false;
    use24h = m['h24'] as bool? ?? false;
    fajrAdjust = m['fa'] as int? ?? 0;
    maghribAdjust = m['ma'] as int? ?? 0;
    final a = m['alerts'];
    if (a is List) alerts = a.whereType<String>().toSet();
  }

  Future<void> save() async {
    await store.writeMap('prefs', {
      if (place != null) 'place': place!.toJson(),
      'method': methodId,
      'hanafi': hanafi,
      'h24': use24h,
      'fa': fajrAdjust,
      'ma': maghribAdjust,
      'alerts': alerts.toList(),
    });
    notifyListeners();
  }

  void update(void Function(AppState s) change) {
    change(this);
    save();
    rescheduleAlerts();
  }

  void setPlace(Place p, {bool keepMethod = false}) {
    place = p;
    if (!keepMethod && p.country.isNotEmpty) methodId = countryByCode(p.country).method;
    save();
    rescheduleAlerts();
  }

  CalcMethod get method => methodById(methodId);

  double get qibla => qiblaBearing(place!.lat, place!.lng);
  double get kaabaKm => distanceToKaaba(place!.lat, place!.lng);

  /// فرق توقيت الهاتف في هذا اليوم (يشمل التوقيت الصيفي).
  static double offsetOn(DateTime d) => DateTime(d.year, d.month, d.day, 12).timeZoneOffset.inMinutes / 60;

  DayTimes timesFor(DateTime date, {double? utcOffset}) {
    final p = place!;
    final h = HijriCalendar.fromDate(date);
    return PrayerCalc(
      lat: p.lat,
      lng: p.lng,
      utcOffset: utcOffset ?? offsetOn(date),
      settings: CalcSettings(
        method: method,
        hanafiAsr: hanafi,
        imsakMinutes: 0,
        fajrAdjust: fajrAdjust,
        maghribAdjust: maghribAdjust,
        ramadan: h.hMonth == 9,
      ),
    ).forDate(date);
  }

  /// الصلوات الست لليوم (بلا الإمساك).
  static List<(String, String, DateTime)> prayersOf(DayTimes d) => d.all.where((p) => p.$1 != 'imsak').map((p) => (p.$1, prayerNames[p.$1]!, p.$3)).toList();

  String clock(DateTime t) {
    final mm = t.minute.toString().padLeft(2, '0');
    if (use24h) return '${t.hour.toString().padLeft(2, '0')}:$mm';
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$h:$mm ${t.hour < 12 ? 'ص' : 'م'}';
  }

  /// يجدول تنبيهات الأسبوع القادم للصلوات المختارة (تُجدَّد عند كل فتح للتطبيق).
  Future<void> rescheduleAlerts({DateTime? now}) async {
    if (kIsWeb) return;
    try {
      for (var i = 0; i < 40; i++) {
        await Reminders.instance.cancel(3000 + i);
      }
      if (place == null || alerts.isEmpty) return;
      final n = now ?? DateTime.now();
      var id = 3000;
      for (var day = 0; day < 7 && id < 3040; day++) {
        final d = timesFor(DateTime(n.year, n.month, n.day).add(Duration(days: day)));
        for (final p in prayersOf(d)) {
          if (!alerts.contains(p.$1) || !p.$3.isAfter(n) || id >= 3040) continue;
          await Reminders.instance.schedule(id: id++, title: 'حان وقت صلاة ${p.$2}', body: '${place!.name} · ${clock(p.$3)}', at: p.$3);
        }
      }
    } catch (_) {
      // التنبيهات إضافة، ولا نوقف التطبيق إن فشلت.
    }
  }

  String shareMonth(DateTime month) {
    final b = StringBuffer('مواقيت الصلاة - ${place!.name} - ${monthsAr[month.month - 1]} ${month.year}\n');
    b.writeln('اليوم | الفجر | الشروق | الظهر | العصر | المغرب | العشاء');
    final days = DateTime(month.year, month.month + 1, 0).day;
    for (var i = 1; i <= days; i++) {
      final d = timesFor(DateTime(month.year, month.month, i));
      b.writeln('$i | ${prayersOf(d).map((p) => clock(p.$3)).join(' | ')}');
    }
    b.writeln('طريقة الحساب: ${method.ar}');
    return b.toString();
  }
}

const weekdaysAr = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
const monthsAr = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
String dateAr(DateTime d) => '${weekdaysAr[d.weekday - 1]} ${d.day} ${monthsAr[d.month - 1]}';
