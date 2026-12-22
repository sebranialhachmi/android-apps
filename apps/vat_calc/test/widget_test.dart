import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vat_calc/pages/home_page.dart';

void main() {
  testWidgets('استخراج الضريبة من 115', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    Fmt.currency = 'ر.س';
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store)),
    ));
    await tester.tap(find.text('استخراج الضريبة'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '١١٥');
    await tester.pump();
    expect(find.text('100 ر.س'), findsOneWidget);
    expect(find.text('15 ر.س'), findsOneWidget);
  });
}
