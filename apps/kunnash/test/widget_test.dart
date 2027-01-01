import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kunnash/data/app_data.dart';
import 'package:kunnash/pages/root_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppData> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  LocalStore.resetForTests();
  final d = AppData(await LocalStore.open());
  await tester.pumpWidget(ValueListenableBuilder<String>(
    valueListenable: CoreLang.code,
    builder: (context, lang, child) => MaterialApp(
      home: Directionality(textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr, child: RootPage(data: d)),
    ),
  ));
  await tester.pumpAndSettle();
  return d;
}

void main() {
  testWidgets('أول تشغيل: لغة، عملة، ملف، ثم مصروف ينقص الرصيد', (tester) async {
    final d = await pumpApp(tester);
    expect(find.text('اختر اللغة'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('درهم إماراتي'));
    await tester.pumpAndSettle();
    expect(d.profile.currency, 'AED');
    await tester.tap(find.text('التالي').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'بلال');
    await tester.enterText(find.byType(TextField).at(1), '7000');
    await tester.ensureVisible(find.text('ابدأ'));
    await tester.tap(find.text('ابدأ'));
    await tester.pumpAndSettle();
    expect(d.isSetUp, isTrue);
    expect(find.text('7,000 د.إ'), findsWidgets);

    await tester.tap(find.text('مصروف').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '2000');
    await tester.tap(find.text('تسوّق'));
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(d.balance, 5000);
    expect(find.text('5,000 د.إ'), findsWidgets);

    // مهامي: مهمة يومية تظهر اليوم، ثم «انتهت».
    await tester.tap(find.text('مهامي').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('مهمة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'أتصل بالبنك');
    await tester.tap(find.text('عمل').last);
    await tester.tap(find.text('يومي'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('حفظ'));
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(d.tasks.single.title, 'أتصل بالبنك');
    expect(find.text('أتصل بالبنك'), findsOneWidget);
    expect(find.text('أنجزت 0 من 1'), findsOneWidget);
    await tester.tap(find.byTooltip('انتهت'));
    await tester.pumpAndSettle();
    expect(find.text('أنجزت 1 من 1'), findsOneWidget);
    expect(d.exportMap()['tasks'], hasLength(1));

    for (final tab in ['مصاريفي', 'مهامي', 'الحصالة', 'الديون']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
    }
    expect(find.text('الديون'), findsWidgets);

    // الديون: شخص جديد مع مبلغه في نفس الخطوة.
    await tester.tap(find.text('الديون').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('شخص'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'الاسم'), 'سمير');
    await tester.enterText(find.widgetWithText(TextField, 'المبلغ'), '1500');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(d.ledger.people.single.name, 'سمير');
    expect(d.ledger.balanceOf(d.ledger.people.single.id), 1500);
    expect(d.balance, 3500);

    // المحفظة: حساب باليورو منفصل عن الرصيد.
    await tester.tap(find.text('الرئيسية').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('المحفظة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حساب أو بطاقة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'الاسم، مثل: حسابي باليورو'), 'حسابي في فرنسا');
    await tester.enterText(find.widgetWithText(TextField, 'الرصيد الحالي'), '800');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(d.accounts.single.balance, 800);
    expect(d.balance, 3500);
  });

  testWidgets('اختيار الإنجليزية يغيّر الواجهة', (tester) async {
    final d = await pumpApp(tester);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your language'), findsOneWidget);
    expect(d.profile.language, 'en');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Start'));
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Available balance'), findsOneWidget);
    for (final tab in ['Spending', 'Tasks', 'Savings', 'Debts', 'Home']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
    }
    await d.setLanguage('ar');
  });
}
