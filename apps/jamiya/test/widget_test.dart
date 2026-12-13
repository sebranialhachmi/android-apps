import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jamiya/pages/home_page.dart';
import 'package:jamiya/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('الشاشة الأولى فارغة', (tester) async {
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = JamiyaStore(await LocalStore.open());
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: HomePage(store: store, scheduleOnOpen: false),
      ),
    ));
    expect(find.text('لا توجد جمعيات'), findsOneWidget);
  });
}
