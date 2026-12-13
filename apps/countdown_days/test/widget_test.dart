import 'package:app_core/app_core.dart';
import 'package:countdown_days/pages/home_page.dart';
import 'package:countdown_days/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('أول تشغيل يعرض المناسبات الجاهزة، وإضافة مناسبة جديدة', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = EventStore(await LocalStore.open());

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: HomePage(store: store),
    ));
    await tester.pumpAndSettle();
    expect(find.text('رمضان'), findsOneWidget);
    expect(find.text('الراتب'), findsOneWidget);

    await tester.tap(find.text('مناسبة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'السفر');
    await tester.ensureVisible(find.text('حفظ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('السفر'), findsOneWidget);
    expect(store.load().length, 5);
  });
}
