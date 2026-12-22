import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rakat_counter/pages/home_page.dart';
import 'package:rakat_counter/rakat.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('سجدتان = ركعة، والتشهد الأول بعد الثانية', () {
    final c = PrayerCount(4);
    expect(c.current, 1);
    expect(c.add(), isFalse);
    expect(c.add(), isTrue);
    expect(c.current, 2);
    c.add();
    c.add();
    expect(c.firstTashahhud, isTrue);
    for (var i = 0; i < 4; i++) {
      c.add();
    }
    expect(c.done, isTrue);
    expect(c.add(), isFalse);
    c.undo();
    expect(c.done, isFalse);
    expect(PrayerCount(2)..add()..add(), isA<PrayerCount>());
    expect((PrayerCount(2)..add()..add()).firstTashahhud, isFalse);
  });

  testWidgets('صلاة الفجر حتى النهاية', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الفجر'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      await tester.tapAt(const Offset(180, 600));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.pumpAndSettle();
    expect(find.text('انتهت'), findsOneWidget);
    await tester.tap(find.text('تم'));
    await tester.pumpAndSettle();
    expect(find.text('صلواتك المعدودة اليوم: 1'), findsOneWidget);
  });
}
