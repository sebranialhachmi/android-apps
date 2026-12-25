// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لصيانة السيارة. التشغيل: flutter test test_store
// صفحة الحساب (cloud_sync) لا تظهر هنا لأن CloudSync غير مهيأ في الاختبار.
import 'package:app_core/app_core.dart';
import 'package:car_care/config.dart';
import 'package:car_care/models.dart';
import 'package:car_care/pages/home_page.dart';
import 'package:car_care/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'car_care';

Future<CarStore> sample() async {
  SharedPreferences.setMockInitialValues({
    'app_core.onboarded.v1': true,
    'app_core.theme': 'light',
    'app_core.lang': 'ar',
    'app_core.currency': 'SAR',
  });
  LocalStore.resetForTests();
  final store = CarStore(await LocalStore.open());
  final now = DateTime.now();
  DateTime inDays(int d) => DateTime(now.year, now.month, now.day + d);

  final camry = Car(name: 'تويوتا كامري 2021', km: 68450, items: [
    MaintItem(kind: ItemKind.oil, dueDate: inDays(41), dueKm: 68900, everyMonths: 6, everyKm: 5000),
    MaintItem(kind: ItemKind.inspection, dueDate: inDays(12)),
    MaintItem(kind: ItemKind.insurance, dueDate: inDays(-4)),
    MaintItem(kind: ItemKind.registration, dueDate: inDays(214)),
    MaintItem(kind: ItemKind.battery, dueDate: inDays(305), everyMonths: 24),
    MaintItem(kind: ItemKind.tyres, dueDate: inDays(690), dueKm: 103900, everyMonths: 48, everyKm: 40000),
  ], log: [
    LogEntry(inDays(-139), 63900, 'تغيير الزيت', 185),
    LogEntry(inDays(-190), 61200, 'الفرامل', 420),
    LogEntry(inDays(-353), 56750, 'الفحص التقني', 115),
    LogEntry(inDays(-365), 55900, 'التأمين', 1350),
    LogEntry(inDays(-420), 53400, 'البطارية', 450),
    LogEntry(inDays(-770), 43900, 'الإطارات', 1600),
  ]);
  final elantra = Car(name: 'هيونداي إلنترا 2019', km: 112300, items: [
    MaintItem(kind: ItemKind.oil, dueDate: inDays(95), dueKm: 116800, everyMonths: 6, everyKm: 5000),
    MaintItem(kind: ItemKind.inspection, dueDate: inDays(160)),
    MaintItem(kind: ItemKind.insurance, dueDate: inDays(240)),
    MaintItem(kind: ItemKind.registration, dueDate: inDays(400)),
  ]);
  final patrol = Car(name: 'نيسان باترول 2023', km: 24800, items: [
    MaintItem(kind: ItemKind.oil, dueDate: inDays(20), dueKm: 25000, everyMonths: 6, everyKm: 5000),
    MaintItem(kind: ItemKind.inspection, dueDate: inDays(300)),
    MaintItem(kind: ItemKind.insurance, dueDate: inDays(180)),
  ]);
  await store.save([camry, elantra, patrol]);
  return store;
}

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    final store = await sample();
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: HomePage(store: store, scheduleOnOpen: false))));
    await tester.pumpAndSettle();
    await precacheAll(tester);
    await takeShot(tester, app, '01_home');

    await tester.tap(find.text('تويوتا كامري 2021'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '02_car');

    await tester.tap(find.text('السجل'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '03_log');

    await tester.tap(find.text('المواعيد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تغيير الزيت'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '04_item');
  });
}
