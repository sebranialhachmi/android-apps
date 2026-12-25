// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لحديث اليوم. التشغيل: flutter test test_store
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadith_daily/config.dart';
import 'package:hadith_daily/hadith.dart';
import 'package:hadith_daily/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'hadith_daily';

/// يوم يكون حديثه «إن الله لا ينظر إلى صوركم…».
DateTime dayFor(int index) {
  var d = DateTime(2027, 1, 1);
  while (dayIndex(d) != index) {
    d = d.add(const Duration(days: 1));
  }
  return d;
}

/// يحاكي الخطوط البديلة في أندرويد للرموز التي ليست في خط تجوّل.
class SystemFallback extends StatelessWidget {
  const SystemFallback({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    const fb = ['Amiri', 'DejaVu Sans'];
    return Theme(
      data: th.copyWith(
        textTheme: th.textTheme.apply(fontFamilyFallback: fb),
        primaryTextTheme: th.primaryTextTheme.apply(fontFamilyFallback: fb),
      ),
      child: child,
    );
  }
}

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
    // على الهاتف يرسم النظام «ﷺ» والسهم «←» بخطوطه البديلة؛ في الاختبار نحمّل خطين بديلين لهما.
    for (final (family, file) in [('Amiri', 'Amiri-Regular.ttf'), ('DejaVu Sans', 'DejaVuSans.ttf')]) {
      final bytes = File('test_store/fonts/$file').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
    }
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    SharedPreferences.setMockInitialValues({'app_core.onboarded.v1': true});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await store.writeList('favs', [for (final i in [5, 6, 20, 28]) {'i': i}]);
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: SystemFallback(child: HomePage(store: store, today: dayFor(11))))));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '01_today');

    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await takeShot(tester, app, '02_saved');

    await tester.tap(find.byIcon(Icons.list_alt_rounded));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '03_all');

    await tester.enterText(find.byType(TextField), 'صدقة');
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await takeShot(tester, app, '04_search');
  });
}
