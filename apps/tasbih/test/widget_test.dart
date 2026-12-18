import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tasbih/pages/home_page.dart';

void main() {
  testWidgets('العدّ والتصفير', (tester) async {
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
    expect(find.text('0'), findsWidgets);
    await tester.tap(find.text('من 33'));
    await tester.tap(find.text('من 33'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsWidgets);
    expect(store.getInt('count'), 2);
    await tester.tap(find.text('تصفير'));
    await tester.pumpAndSettle();
    expect(store.getInt('count'), 0);
  });
}
