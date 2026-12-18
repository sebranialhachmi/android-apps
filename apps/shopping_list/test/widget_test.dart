import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping_list/pages/home_page.dart';

void main() {
  testWidgets('قائمة جديدة وإضافة وتعليم', (tester) async {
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
    expect(find.text('ابدأ أول قائمة'), findsOneWidget);
    await tester.tap(find.text('قائمة جديدة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'مقاضي');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'طماطم 2');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('طماطم'), findsOneWidget);
    await tester.tap(find.text('خبز'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1 من 2'), findsOneWidget);
    expect(store.readList('lists').length, 1);
  });
}
