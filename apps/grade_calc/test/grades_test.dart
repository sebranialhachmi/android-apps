import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grade_calc/grades.dart';
import 'package:grade_calc/pages/root_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('مجاميع معاملات الشعب', () {
    double total(String id) => bacStreams.firstWhere((s) => s.id == id).subjects.fold(0.0, (a, b) => a + b.$2);
    expect(total('sci'), 30);
    expect(total('math'), 29);
    expect(total('tech'), 33);
    expect(total('eco'), 34);
    expect(total('lit'), 27);
    expect(total('lang'), 28);
    expect(bemSubjects().where((s) => !s.bonusOnly && !s.optional).fold(0.0, (a, b) => a + b.coef), 25);
  });

  test('المعدل الموزون والمواد بلا معامل', () {
    final s = bemSubjects();
    for (final x in s) {
      x.note = 12;
    }
    s.firstWhere((x) => x.name == 'التربية التشكيلية').note = 19; // +9
    s.firstWhere((x) => x.name == 'التربية الموسيقية').note = 8; // لا شيء
    final r = weightedAverage(s);
    expect(r.coefTotal, 25);
    expect(r.average, closeTo((12 * 25 + 9) / 25, 1e-9));
    expect(r.missing, 0);
  });

  test('الإنقاذ في البيام', () {
    expect(bemTransfer(11, null).passedBem, isTrue);
    final x = bemTransfer(9, 11.5);
    expect(x.rescue, 10.25);
    expect(x.moves, isTrue);
    expect(bemTransfer(8, 9).moves, isFalse);
  });

  test('GPA من 5 ومن 4 والتراكمي', () {
    final c = [Course(hours: 3, grade: 'A+'), Course(hours: 2, grade: 'B')];
    expect(gpa(c, five: true).term, closeTo((5 * 3 + 4 * 2) / 5, 1e-9));
    expect(gpa(c, five: false).term, closeTo((4 * 3 + 3 * 2) / 5, 1e-9));
    final cum = gpa(c, five: true, prevGpa: 4, prevHours: 15).cumulative!;
    expect(cum, closeTo((23 + 60) / 20, 1e-9));
    expect(gpaRating(4.6, five: true), 'ممتاز');
    expect(gpaRating(3.6, five: false), 'ممتاز');
  });

  test('معدل المادة الفصلي', () {
    expect(subjectTermAverage(evaluation: 14, tests: [12, 16], exam: 10), (14 + 14 + 20) / 4);
  });

  testWidgets('حساب البكالوريا وتبديل الشعبة', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: RootPage(store: store))));
    await tester.pumpAndSettle();
    expect(find.text('معدل البكالوريا · علوم تجريبية'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, '16');
    await tester.pumpAndSettle();
    expect(find.text('16'), findsWidgets);
    await tester.tap(find.text('رياضيات'));
    await tester.pumpAndSettle();
    expect(find.text('معدل البكالوريا · رياضيات'), findsOneWidget);
    await tester.tap(find.text('الجامعة'));
    await tester.pumpAndSettle();
    expect(find.text('المعدل الفصلي'), findsOneWidget);
    await tester.tap(find.text('البيام'));
    await tester.pumpAndSettle();
    expect(find.text('معدل شهادة التعليم المتوسط'), findsOneWidget);
    await tester.tap(find.text('الفصل'));
    await tester.pumpAndSettle();
    expect(find.text('أضف مادة'), findsOneWidget);
  });

  testWidgets('تصفير الخانات يفرّغ النقاط', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: RootPage(store: store))));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '17');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '17'), findsOneWidget);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('تصفير الخانات'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('تصفير الخانات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نعم').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '17'), findsNothing);
  });
}
