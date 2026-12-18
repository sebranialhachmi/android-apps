import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadith_daily/hadith.dart';
import 'package:hadith_daily/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('حديث اليوم والحفظ والتنقل', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    final day = DateTime(2027, 1, 1);
    await tester.pumpWidget(MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store, today: day)),
    ));
    await tester.pumpAndSettle();
    final i = dayIndex(day);
    expect(find.text('«${hadiths[i].$1}»'), findsOneWidget);
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(store.readList('favs').length, 1);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('«${hadiths[(i + 1) % hadiths.length].$1}»'), findsOneWidget);
  });
}
