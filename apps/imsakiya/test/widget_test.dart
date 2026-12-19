import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imsakiya/pages/root_page.dart';
import 'package:imsakiya/pages/today_tab.dart';
import 'package:imsakiya/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('اختيار المدينة ثم التنقل بين الأقسام', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final state = AppState(await LocalStore.open());
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: RootPage(state: state))));
    await tester.pumpAndSettle();
    expect(find.text('أين تصوم هذا العام؟'), findsOneWidget);
    await tester.tap(find.text('الجزائر'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'أدرار');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'أدرار'));
    await tester.pumpAndSettle();
    expect(state.place?.name, 'أدرار');
    expect(find.text('الإمساك'), findsWidgets);
    await tester.tap(find.text('الإمساكية'));
    await tester.pumpAndSettle();
    expect(find.text('مشاركة'), findsOneWidget);
    await tester.tap(find.text('ختمتي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(state.juzDone, 1);
    await tester.tap(find.text('أدعية'));
    await tester.pumpAndSettle();
    expect(find.text('دعاء الإفطار'), findsOneWidget);
  });

  testWidgets('في رمضان: العدّ التنازلي للإفطار', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final state = AppState(await LocalStore.open());
    state.setPlace(const Place(name: 'مكة', lat: 21.4225, lng: 39.8262, utcOffset: 3, country: 'SA'));
    await tester.pumpWidget(MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: Scaffold(body: TodayTab(state: state, now: DateTime.utc(2027, 2, 12, 10, 0)))),
    ));
    await tester.pumpAndSettle();
    expect(find.text('اليوم 5 من رمضان'), findsOneWidget);
    expect(find.text('باقي على الإفطار'), findsOneWidget);
  });
}
