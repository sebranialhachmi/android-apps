import 'package:app_core/app_core.dart';
import 'package:card_scores/pages/home_page.dart';
import 'package:card_scores/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('الشاشة الرئيسية تعرض الألعاب ويبدأ الإعداد', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = MatchStore(await LocalStore.open());
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: HomePage(store: store),
      ),
    ));
    expect(find.text('بلوت'), findsOneWidget);
    expect(find.text('هاند'), findsOneWidget);
    await tester.tap(find.text('بلوت'));
    await tester.pumpAndSettle();
    expect(find.text('ابدأ الصكة'), findsOneWidget);
    await tester.tap(find.text('ابدأ الصكة'));
    await tester.pumpAndSettle();
    expect(find.text('جولة جديدة'), findsOneWidget);
    expect(store.loadCurrent(), isNotNull);
  });

  testWidgets('صكة كاملة على شاشة صغيرة حتى إعلان الفائز', (tester) async {
    tester.view.physicalSize = const Size(720, 1480); // 360×740
    tester.view.devicePixelRatio = 2.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = MatchStore(await LocalStore.open());
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: HomePage(store: store),
      ),
    ));
    await tester.tap(find.text('بلوت'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ الصكة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('جولة جديدة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '160');
    await tester.enterText(find.byType(TextField).last, '2');
    await tester.tap(find.text('حفظ الجولة'));
    await tester.pumpAndSettle();
    expect(find.text('مبروك لنا'), findsOneWidget);
    await tester.tap(find.text('إغلاق'));
    await tester.pumpAndSettle();
    expect(store.loadHistory().length, 1);
    expect(find.text('صكة جديدة'), findsOneWidget);
  });
}
