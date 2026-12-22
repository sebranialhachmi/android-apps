import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shift_calendar/pages/root_page.dart';
import 'package:shift_calendar/shifts.dart';
import 'package:shift_calendar/store.dart';

void main() {
  test('النمط يتكرر، والتعديل اليدوي يغلبه', () {
    final s = Schedule(pattern: 'DDDDOOOO', start: DateTime(2026, 12, 1));
    expect(s.on(DateTime(2026, 12, 1)), ShiftType.day);
    expect(s.on(DateTime(2026, 12, 5)), ShiftType.off);
    expect(s.on(DateTime(2026, 12, 9)), ShiftType.day);
    expect(s.on(DateTime(2026, 11, 30)), ShiftType.off); // قبل البداية
    s.setOverride(DateTime(2026, 12, 2), ShiftType.off);
    expect(s.on(DateTime(2026, 12, 2)), ShiftType.off);
    expect(s.nextOff(DateTime(2026, 12, 1)), DateTime(2026, 12, 2));
    s.setOverride(DateTime(2026, 12, 2), null);
    expect(s.isOverridden(DateTime(2026, 12, 2)), isFalse);
    expect(s.startAt(DateTime(2026, 12, 1)), DateTime(2026, 12, 1, 7));
    expect(s.monthCounts(DateTime(2026, 12))[ShiftType.day], 16);
    final again = Schedule.fromJson(s.toJson());
    expect(again.on(DateTime(2026, 12, 9)), ShiftType.day);
  });

  testWidgets('أول تشغيل: اختيار نمط ثم التقويم', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = ShiftStore(await LocalStore.open());
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: RootPage(store: store))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نهار، ليل، ثم يومان راحة'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('ابدأ'), 300, scrollable: find.byType(Scrollable).first);
    await tester.runAsync(() async {
      await tester.tap(find.text('ابدأ'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();
    expect(store.schedule.pattern, 'DNOO');
    expect(find.textContaining('اليوم،'), findsOneWidget);
  });
}
