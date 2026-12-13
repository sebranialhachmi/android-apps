import 'package:app_core/app_core.dart';
import 'package:debt_book/pages/home_page.dart';
import 'package:debt_book/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('إضافة شخص ودَين وسداد', (tester) async {
    tester.view.physicalSize = const Size(720, 1480);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = LedgerStore(await LocalStore.open());
    await tester.pumpWidget(MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store)),
    ));
    expect(find.text('دفترك فارغ'), findsOneWidget);
    await tester.tap(find.text('إضافة شخص'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'أبو فهد');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('الحساب خالص'), findsOneWidget);

    await tester.tap(find.text('أعطيت'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '١٠٠');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('أخذت'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '30');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('لك عنده'), findsOneWidget);
    expect(find.text('70 ر.س'), findsOneWidget);
    expect(store.load().entries.length, 2);
  });
}
