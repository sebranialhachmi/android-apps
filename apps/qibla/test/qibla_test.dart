import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qibla/compass.dart';
import 'package:qibla/pages/prayers_tab.dart';
import 'package:qibla/pages/root_page.dart';
import 'package:qibla/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  LocalStore.resetForTests();
  return AppState(await LocalStore.open());
}

void main() {
  test('اتجاه القبلة والمسافة', () {
    expect(qiblaBearing(36.7538, 3.0588), closeTo(105.4, 1)); // الجزائر
    expect(qiblaBearing(30.0444, 31.2357), closeTo(136.1, 1.5)); // القاهرة
    expect(qiblaBearing(24.7136, 46.6753), closeTo(244.6, 1.5)); // الرياض
    expect(distanceToKaaba(24.7136, 46.6753), closeTo(790, 20));
  });

  test('البوصلة: الشمال أمام الهاتف = 0، وعلى يمينه = 270', () {
    expect(Compass.headingFrom([0, 0, 9.8], [0, 30, -40]), closeTo(0, .5));
    expect(Compass.headingFrom([0, 0, 9.8], [30, 0, -40]), closeTo(270, .5));
    expect(Compass.headingFrom([0, 0, 9.8], [-30, 0, -40]), closeTo(90, .5));
  });

  test('الأوقات والتنبيهات والحفظ', () async {
    final s = await fresh();
    s.setPlace(const Place(name: 'القاهرة', lat: 30.0444, lng: 31.2357, country: 'EG'));
    expect(s.methodId, 'egypt');
    final d = s.timesFor(DateTime(2027, 2, 15), utcOffset: 2);
    expect(d.maghrib.hour, 17);
    expect(AppState.prayersOf(d).length, 6);
    s.update((x) => x.alerts.add('fajr'));
    final again = AppState(s.store);
    expect(again.alerts, {'fajr'});
    expect(s.shareMonth(DateTime(2027, 2)), contains('القاهرة'));
  });

  testWidgets('اختيار المدينة ثم الأقسام', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = await fresh();
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: RootPage(state: state))));
    await tester.pumpAndSettle();
    expect(find.text('أين تصلّي؟'), findsOneWidget);
    await tester.tap(find.text('السعودية'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'الرياض'));
    await tester.pumpAndSettle();
    expect(state.place?.name, 'الرياض');
    expect(find.textContaining('الصلاة القادمة'), findsOneWidget);
    await tester.tap(find.text('القبلة'));
    await tester.pumpAndSettle();
    expect(find.text('القبلة من الشمال'), findsOneWidget);
    await tester.tap(find.text('الشهر'));
    await tester.pumpAndSettle();
    expect(find.text('اليوم'), findsOneWidget);
  });

  testWidgets('الصلاة القادمة بعد العصر هي المغرب', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = await fresh();
    state.setPlace(const Place(name: 'مكة', lat: 21.4225, lng: 39.8262, country: 'SA'));
    final asr = AppState.prayersOf(state.timesFor(DateTime(2027, 2, 15)))[3].$3;
    await tester.pumpWidget(MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: Scaffold(body: PrayersTab(state: state, now: asr.add(const Duration(minutes: 5))))),
    ));
    await tester.pumpAndSettle();
    expect(find.text('الصلاة القادمة: المغرب'), findsOneWidget);
  });
}
