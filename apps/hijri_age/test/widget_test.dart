import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hijri_age/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('اليوم والتحويل والعمر', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'birth': DateTime(1990, 5, 20).toIso8601String()});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: HomePage(store: store, today: DateTime(2024, 3, 11)),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('1 رمضان'), findsOneWidget);
    expect(find.text('1445 هـ'), findsOneWidget);
    await tester.tap(find.text('تحويل'));
    await tester.pumpAndSettle();
    expect(find.text('1 رمضان 1445 هـ'), findsOneWidget);
    await tester.tap(find.text('العمر'));
    await tester.pumpAndSettle();
    expect(find.text('33 سنة'), findsOneWidget);
  });
}
