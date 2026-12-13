import 'package:app_core/app_core.dart';
import 'package:car_care/pages/home_page.dart';
import 'package:car_care/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('الشاشة الأولى فارغة', (tester) async {
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = CarStore(await LocalStore.open());
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: HomePage(store: store, scheduleOnOpen: false),
      ),
    ));
    expect(find.text('أضف سيارتك'), findsOneWidget);
  });
}
