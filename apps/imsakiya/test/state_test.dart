import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imsakiya/cities.dart';
import 'package:imsakiya/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  LocalStore.resetForTests();
  return AppState(await LocalStore.open());
}

void main() {
  test('رمضان 1448 يبدأ 8 فبراير 2027 والجدول 30 يومًا', () async {
    final s = await fresh();
    final dz = countryByCode('DZ');
    s.setPlace(Place(name: 'أدرار', lat: 27.8743, lng: -0.2939, utcOffset: dz.utcOffset, country: 'DZ'));
    expect(s.methodId, 'algeria');
    expect(s.ramadanStart, DateTime(2027, 2, 8));
    expect(s.ramadanTable.length, 30);
    expect(s.ramadanDay(DateTime(2027, 2, 8)), 1);
    expect(s.ramadanDay(DateTime(2027, 3, 9)), 30);
    expect(s.ramadanDay(DateTime(2027, 3, 10)), 0);
    final d1 = s.ramadanTable.first;
    expect(d1.imsak.isBefore(d1.fajr), isTrue);
    expect(d1.fajr.difference(d1.imsak).inMinutes, 10);
    expect(d1.maghrib.hour, inInclusiveRange(17, 19));
    s.update((x) => x.startShift = 1);
    expect(s.ramadanStart, DateTime(2027, 2, 9));
  });

  test('أم القرى: العشاء بعد المغرب بساعتين في رمضان', () async {
    final s = await fresh();
    final c = countryByCode('SA').cities.first;
    s.setPlace(Place(name: c.ar, lat: c.lat, lng: c.lng, utcOffset: 3, country: 'SA'));
    final d = s.ramadanTable[3];
    expect(d.isha.difference(d.maghrib).inMinutes, 120);
    final before = s.timesFor(DateTime(2027, 1, 20));
    expect(before.isha.difference(before.maghrib).inMinutes, 90);
  });

  test('التوقيت المحلي والختمة والحفظ', () async {
    final s = await fresh();
    s.setPlace(const Place(name: 'مكة', lat: 21.42, lng: 39.83, utcOffset: 3, country: 'SA'));
    final now = s.nowAtPlace(DateTime.utc(2027, 2, 10, 12, 0));
    expect(now, DateTime(2027, 2, 10, 15, 0));
    expect(s.toInstant(DateTime(2027, 2, 10, 15, 0)), DateTime.utc(2027, 2, 10, 12, 0));
    expect(s.clock(DateTime(2027, 2, 10, 18, 5)), '6:05 م');
    for (var i = 0; i < 30; i++) {
      s.toggleJuz(i);
    }
    s.newKhatma();
    expect(s.khatmas, 1);
    expect(s.juzDone, 0);
    final again = AppState(s.store);
    expect(again.place?.name, 'مكة');
    expect(again.khatmas, 1);
    expect(s.shareTable(), contains('إمساكية رمضان 1448'));
  });
}
