import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saudi_calcs/pages/home_page.dart';

void main() {
  testWidgets('حاسبة الضريبة من الشاشة الرئيسية', (tester) async {
    Fmt.currency = 'ر.س';
    await tester.pumpWidget(const MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: HomePage()),
    ));
    await tester.tap(find.text('ضريبة القيمة المضافة 15%'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '٢٠٠');
    await tester.pump();
    expect(find.text('230 ر.س'), findsWidgets);
    expect(find.text('30 ر.س'), findsOneWidget);
  });
}
