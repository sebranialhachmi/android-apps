import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:team_split/pages/home_page.dart';

void main() {
  testWidgets('إضافة لاعبين وتقسيمهم', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store)),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'أحمد، خالد، سعد، فهد');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('4 لاعبًا حاضرًا'), findsOneWidget);
    await tester.tap(find.text('قسّم الفرق'));
    await tester.pumpAndSettle();
    expect(find.text('الفريق الأخضر'), findsOneWidget);
  });
}
