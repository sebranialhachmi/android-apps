import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_scanner/content.dart';
import 'package:qr_scanner/history.dart';
import 'package:qr_scanner/pages/root_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<History> fresh() async {
  SharedPreferences.setMockInitialValues({});
  LocalStore.resetForTests();
  return History(await LocalStore.open());
}

void main() {
  test('تمييز أنواع المحتوى', () {
    expect(ScanContent('https://example.com/a').kind, Kind.url);
    expect(ScanContent('https://example.com/a').host, 'example.com');
    expect(ScanContent('www.site.dz').url, 'https://www.site.dz');
    expect(ScanContent('tel:+213555').kind, Kind.phone);
    expect(ScanContent('6111234567890').kind, Kind.product);
    expect(ScanContent('مرحبا').kind, Kind.text);
    final w = ScanContent(r'WIFI:T:WPA;S:My\;Net;P:pa\:ss;;');
    expect(w.kind, Kind.wifi);
    expect(w.wifi['S'], 'My;Net');
    expect(w.wifi['P'], 'pa:ss');
  });

  test('تحذير الروابط غير المشفرة والمقلدة', () {
    expect(ScanContent('https://example.com/a').urlWarning, isNull);
    expect(ScanContent('http://example.com').urlWarning, contains('غير مشفّر'));
    expect(ScanContent('https://xn--pple-43d.com').urlWarning, contains('حروف غير معتادة'));
    expect(ScanContent('hello').urlWarning, isNull);
  });

  test('إنشاء رمز واي فاي ثم قراءته', () {
    final raw = wifiQr('بيت;1', 'a:b');
    final w = ScanContent(raw).wifi;
    expect(w['S'], 'بيت;1');
    expect(w['P'], 'a:b');
    expect(ScanContent(wifiQr('Open', '')).wifi['T'], 'nopass');
  });

  test('السجل: إضافة بلا تكرار، مفضلة، مسح', () async {
    final h = await fresh();
    final now = DateTime.now();
    h.add(Scan(raw: 'a', at: now));
    h.add(Scan(raw: 'a', at: now.add(const Duration(seconds: 2))));
    h.add(Scan(raw: 'b', at: now));
    expect(h.items.length, 2);
    h.toggleFav(h.items.last);
    h.clear();
    expect(h.items.map((e) => e.raw), ['a']);
    expect(History(h.store).items.single.fav, isTrue);
  });

  testWidgets('إنشاء رمز لرابط يظهر في السجل', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final h = await fresh();
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: RootPage(history: h))));
    await tester.pumpAndSettle();
    expect(find.text('امسح من صورة'), findsOneWidget);
    await tester.tap(find.text('إنشاء'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'example.com');
    await tester.tap(find.text('أنشئ الرمز'));
    await tester.pumpAndSettle();
    expect(find.text('شارك الرمز صورة'), findsOneWidget);
    expect(h.items.single.raw, 'https://example.com');
    await tester.tap(find.text('السجل').last);
    await tester.pumpAndSettle();
    expect(find.text('example.com'), findsOneWidget);
    await tester.tap(find.text('example.com'));
    await tester.pumpAndSettle();
    expect(find.text('افتح الرابط'), findsOneWidget);
  });
}
