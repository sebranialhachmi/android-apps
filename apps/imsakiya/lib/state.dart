import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

import 'package:hijri/hijri_calendar.dart';
import 'package:home_widget/home_widget.dart';

import 'cities.dart';
import 'prayer.dart';

/// المكان المختار: مدينة جاهزة أو موقع الجهاز.
class Place {
  const Place({required this.name, required this.lat, required this.lng, required this.utcOffset, required this.country, this.gps = false});
  final String name;
  final double lat;
  final double lng;
  final double utcOffset;
  final String country;
  final bool gps;

  Map<String, dynamic> toJson() => {'n': name, 'la': lat, 'lo': lng, 'o': utcOffset, 'c': country, 'g': gps};
  static Place fromJson(Map<String, dynamic> j) => Place(
        name: j['n'] as String? ?? '',
        lat: (j['la'] as num).toDouble(),
        lng: (j['lo'] as num).toDouble(),
        utcOffset: (j['o'] as num).toDouble(),
        country: j['c'] as String? ?? '',
        gps: j['g'] as bool? ?? false,
      );
}

const ramadanYear = 1448;

class AppState extends ChangeNotifier {
  AppState(this.store) {
    _load();
  }
  final LocalStore store;

  Place? place;
  String methodId = 'mwl';
  bool hanafi = false;
  int imsakMinutes = 10;
  int fajrAdjust = 0;
  int maghribAdjust = 0;

  /// تقديم أو تأخير بداية رمضان يومًا حسب إعلان بلدك.
  int startShift = 0;
  bool use24h = false;
  bool suhoorReminder = false;
  int suhoorMinutes = 30;
  bool iftarReminder = false;
  int iftarMinutes = 10;
  List<bool> juz = List.filled(30, false);
  int khatmas = 0;

  void _load() {
    final m = store.readMap('prefs') ?? {};
    final p = m['place'];
    place = p is Map ? Place.fromJson(Map<String, dynamic>.from(p)) : null;
    methodId = m['method'] as String? ?? 'mwl';
    hanafi = m['hanafi'] as bool? ?? false;
    imsakMinutes = m['imsak'] as int? ?? 10;
    fajrAdjust = m['fa'] as int? ?? 0;
    maghribAdjust = m['ma'] as int? ?? 0;
    startShift = m['shift'] as int? ?? 0;
    use24h = m['h24'] as bool? ?? false;
    suhoorReminder = m['sr'] as bool? ?? false;
    suhoorMinutes = m['srm'] as int? ?? 30;
    iftarReminder = m['ir'] as bool? ?? false;
    iftarMinutes = m['irm'] as int? ?? 10;
    final j = m['juz'];
    if (j is List && j.length == 30) juz = j.map((e) => e == true).toList();
    khatmas = m['kh'] as int? ?? 0;
  }

  Future<void> save() async {
    await store.writeMap('prefs', {
      if (place != null) 'place': place!.toJson(),
      'method': methodId,
      'hanafi': hanafi,
      'imsak': imsakMinutes,
      'fa': fajrAdjust,
      'ma': maghribAdjust,
      'shift': startShift,
      'h24': use24h,
      'sr': suhoorReminder,
      'srm': suhoorMinutes,
      'ir': iftarReminder,
      'irm': iftarMinutes,
      'juz': juz,
      'kh': khatmas,
    });
    notifyListeners();
    syncWidget();
  }

  static String _ymd(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// يرسل الجدول إلى ودجت الشاشة الرئيسية (يختار الودجت سطر اليوم بنفسه).
  Future<void> syncWidget() async {
    if (kIsWeb || place == null) return;
    try {
      final rows = [for (final d in ramadanTable) {'d': _ymd(d.date), 'i': clock(d.imsak), 'm': clock(d.maghrib)}];
      final now = nowAtPlace();
      final today = timesFor(DateTime(now.year, now.month, now.day));
      await HomeWidget.saveWidgetData<String>('city', place!.name);
      await HomeWidget.saveWidgetData<String>('table', jsonEncode(rows));
      await HomeWidget.saveWidgetData<String>('start', _ymd(ramadanStart));
      await HomeWidget.saveWidgetData<String>('today_imsak', clock(today.fajr));
      await HomeWidget.saveWidgetData<String>('today_maghrib', clock(today.maghrib));
      await HomeWidget.updateWidget(qualifiedAndroidName: 'com.bilalapps.imsakiya.ImsakiyaWidget');
    } catch (_) {
      // الودجت إضافة، ولا نوقف التطبيق إن لم يكن مضافًا.
    }
  }

  void update(void Function(AppState s) change) {
    change(this);
    save();
    rescheduleReminders();
  }

  void setPlace(Place p, {bool keepMethod = false}) {
    place = p;
    if (!keepMethod) methodId = countryByCode(p.country).method;
    save();
    rescheduleReminders();
  }

  CalcMethod get method => methodById(methodId);

  /// أول يوم في رمضان (تقويم أم القرى، مع تعديل البلد).
  DateTime get ramadanStart => HijriCalendar().hijriToGregorian(ramadanYear, 9, 1).add(Duration(days: startShift));

  /// نعرض 30 يومًا دائمًا، واليوم الثلاثون "إن اكتمل الشهر".
  static const ramadanDays = 30;

  /// عدد أيام الشهر في تقويم أم القرى (29 أو 30).
  int get ummAlQuraLength => HijriCalendar().getDaysInMonth(ramadanYear, 9);

  DateTime get eidDay => ramadanStart.add(const Duration(days: ramadanDays));

  bool isRamadan(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    return !day.isBefore(ramadanStart) && day.isBefore(ramadanStart.add(const Duration(days: ramadanDays)));
  }

  /// رقم اليوم من رمضان (1..30) أو 0 خارجه.
  int ramadanDay(DateTime d) {
    if (!isRamadan(d)) return 0;
    return DateTime(d.year, d.month, d.day).difference(ramadanStart).inDays + 1;
  }

  DayTimes timesFor(DateTime date) {
    final p = place!;
    return PrayerCalc(
      lat: p.lat,
      lng: p.lng,
      utcOffset: p.utcOffset,
      settings: CalcSettings(
        method: method,
        hanafiAsr: hanafi,
        imsakMinutes: imsakMinutes,
        fajrAdjust: fajrAdjust,
        maghribAdjust: maghribAdjust,
        ramadan: isRamadan(date),
      ),
    ).forDate(date);
  }

  List<DayTimes> get ramadanTable => [for (var i = 0; i < ramadanDays; i++) timesFor(ramadanStart.add(Duration(days: i)))];

  /// الساعة الآن بتوقيت المكان المختار.
  DateTime nowAtPlace([DateTime? now]) {
    final u = (now ?? DateTime.now()).toUtc().add(Duration(minutes: ((place?.utcOffset ?? 0) * 60).round()));
    return DateTime(u.year, u.month, u.day, u.hour, u.minute, u.second);
  }

  /// يحول وقتًا بتوقيت المكان إلى لحظة حقيقية (UTC).
  DateTime toInstant(DateTime wall) =>
      DateTime.utc(wall.year, wall.month, wall.day, wall.hour, wall.minute).subtract(Duration(minutes: ((place?.utcOffset ?? 0) * 60).round()));

  String clock(DateTime t) {
    final mm = t.minute.toString().padLeft(2, '0');
    if (use24h) return '${t.hour.toString().padLeft(2, '0')}:$mm';
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$h:$mm ${t.hour < 12 ? 'ص' : 'م'}';
  }

  int get juzDone => juz.where((e) => e).length;

  void toggleJuz(int i) {
    juz[i] = !juz[i];
    save();
  }

  void newKhatma() {
    if (juzDone == 30) khatmas++;
    juz = List.filled(30, false);
    save();
  }

  /// يجدول تذكيرات السحور والإفطار لأيام رمضان الباقية (بلا إنترنت).
  Future<void> rescheduleReminders() async {
    if (kIsWeb) return;
    try {
      for (var i = 0; i < 31; i++) {
        await Reminders.instance.cancel(1000 + i);
        await Reminders.instance.cancel(2000 + i);
      }
      if (place == null || (!suhoorReminder && !iftarReminder)) return;
      final table = ramadanTable;
      for (var i = 0; i < table.length; i++) {
        final d = table[i];
        if (suhoorReminder) {
          await Reminders.instance.schedule(
            id: 1000 + i,
            title: 'السحور',
            body: 'الإمساك بعد $suhoorMinutes دقيقة تقريبًا (${clock(d.imsak)})',
            at: toInstant(d.imsak.subtract(Duration(minutes: suhoorMinutes))),
          );
        }
        if (iftarReminder) {
          await Reminders.instance.schedule(
            id: 2000 + i,
            title: 'اقترب الإفطار',
            body: 'المغرب ${clock(d.maghrib)}، بعد $iftarMinutes دقائق تقريبًا',
            at: toInstant(d.maghrib.subtract(Duration(minutes: iftarMinutes))),
          );
        }
      }
    } catch (_) {
      // التذكيرات إضافة، ولا نوقف التطبيق إن فشلت.
    }
  }

  String shareTable() {
    final p = place!;
    final b = StringBuffer('إمساكية رمضان $ramadanYear - ${p.name}\n');
    b.writeln('اليوم | التاريخ | الإمساك | الفجر | المغرب | العشاء');
    final t = ramadanTable;
    for (var i = 0; i < t.length; i++) {
      final d = t[i];
      b.writeln('${i + 1} | ${d.date.day}/${d.date.month} | ${clock(d.imsak)} | ${clock(d.fajr)} | ${clock(d.maghrib)} | ${clock(d.isha)}');
    }
    b.writeln('طريقة الحساب: ${method.ar}');
    return b.toString();
  }
}

const weekdaysAr = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
const monthsAr = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
String dateAr(DateTime d) => '${weekdaysAr[d.weekday - 1]} ${d.day} ${monthsAr[d.month - 1]}';
