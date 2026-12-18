import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savings_goals/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('هدف محفوظ يظهر بتقدمه', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'goals': '[{"id":"1","n":"سيارة","t":1000,"i":1,"e":[{"a":250,"t":"2026-01-01T00:00:00.000"}]}]',
    });
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store)),
    ));
    await tester.pumpAndSettle();
    expect(find.text('سيارة'), findsOneWidget);
    expect(find.text('25%'), findsWidgets);
    await tester.tap(find.text('سيارة'));
    await tester.pumpAndSettle();
    expect(find.text('إيداع'), findsOneWidget);
  });
}
