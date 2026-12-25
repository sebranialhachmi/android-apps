// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لحاسبة الضريبة. التشغيل: flutter test test_store
import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vat_calc/config.dart';
import 'package:vat_calc/pages/home_page.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'vat_calc';

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    final now = DateTime.now();
    String ago(int h) => now.subtract(Duration(hours: h)).toIso8601String();
    SharedPreferences.setMockInitialValues({
      'app_core.onboarded.v1': true,
      'app_core.theme': 'light',
      'app_core.lang': 'ar',
      'app_core.currency': 'SAR',
      'rate': '0.15',
      'extract': false,
      'history': jsonEncode([
        {'net': 860.0, 'vat': 129.0, 'rate': 0.15, 'at': ago(2)},
        {'net': 1000.0, 'vat': 150.0, 'rate': 0.15, 'at': ago(5)},
        {'net': 345.0, 'vat': 51.75, 'rate': 0.15, 'at': ago(26)},
      ]),
    });
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: HomePage(store: store))));
    await tester.pumpAndSettle();
    await precacheAll(tester);

    await tester.enterText(find.byType(TextField), '2400');
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await takeShot(tester, app, '01_add');

    await tester.tap(find.text('استخراج الضريبة'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '1150');
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await takeShot(tester, app, '02_extract');

    await tester.tap(find.byType(ActionChip));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '03_rates');
    await tester.tap(find.text('السعودية 15%'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('فاتورة بعدة أصناف'));
    await tester.pumpAndSettle();
    for (final (name, price, qty, incl) in [
      ('قهوة مختصة 250غ', '65', '2', false),
      ('كوب حراري', '89', '1', false),
      ('آلة تحضير يدوية', '230', '1', true),
    ]) {
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      final f = find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField));
      await tester.enterText(f.at(0), name);
      await tester.enterText(f.at(1), price);
      await tester.enterText(f.at(2), qty);
      if (incl) await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byType(TextField), '20');
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await takeShot(tester, app, '04_invoice');
  });
}
