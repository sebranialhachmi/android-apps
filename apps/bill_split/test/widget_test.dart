import 'package:app_core/app_core.dart';
import 'package:bill_split/pages/home_page.dart';
import 'package:bill_split/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('الشاشة الأولى فارغة', (tester) async {
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = GroupStore(await LocalStore.open());
    await tester.pumpWidget(MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store)),
    ));
    expect(find.text('لا توجد مجموعات'), findsOneWidget);
  });
}
