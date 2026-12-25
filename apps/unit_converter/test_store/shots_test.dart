// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لمحول الوحدات. التشغيل: flutter test test_store
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unit_converter/config.dart';
import 'package:unit_converter/pages/home_page.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'unit_converter';

/// يحاكي الخطوط البديلة في أندرويد للسهم «←» الذي ليس في خط تجوّل.
class SystemFallback extends StatelessWidget {
  const SystemFallback({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context);
    const fb = ['DejaVu Sans'];
    TextStyle? f(TextStyle? s) => s?.copyWith(fontFamilyFallback: fb);
    return Theme(
      data: th.copyWith(
        textTheme: th.textTheme.apply(fontFamilyFallback: fb),
        chipTheme: th.chipTheme.copyWith(labelStyle: f(th.chipTheme.labelStyle ?? th.textTheme.labelLarge)),
      ),
      child: child,
    );
  }
}

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
    final bytes = File('test_store/fonts/DejaVuSans.ttf').readAsBytesSync();
    await (FontLoader('DejaVu Sans')..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    SharedPreferences.setMockInitialValues({'app_core.onboarded.v1': true});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await store.setString('cat', 'area');
    await store.setString('favs', 'area|m2|dunam;length|km|mi;weight|kg|lb');
    // أزواج تعطي نتائج طويلة نسبيًا (النتيجة تُكبَّر لتملأ عرض البطاقة).
    for (final (c, f, t) in [('area', 'feddan', 'm2'), ('length', 'km', 'ft'), ('weight', 'kg', 'oz'), ('volume', 'gal_us', 'l')]) {
      await store.setString('from_$c', f);
      await store.setString('to_$c', t);
    }
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: SystemFallback(child: HomePage(store: store)))));
    await tester.pumpAndSettle();

    Future<void> value(String v) async {
      await tester.enterText(find.byType(TextField), v);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    }

    Future<void> cat(String name) async {
      await tester.tap(find.descendant(of: find.byType(ChoiceChip), matching: find.text(name)));
      await tester.pumpAndSettle();
    }

    await value('3');
    await takeShot(tester, app, '01_area');

    await cat('الطول');
    await value('25');
    await takeShot(tester, app, '02_length');

    await cat('الوزن');
    await value('75');
    await takeShot(tester, app, '03_weight');

    await cat('الحجم');
    await value('500');
    await takeShot(tester, app, '04_volume');

    await cat('المساحة');
    await value('3');
    await tester.drag(find.byType(ListView).first, const Offset(0, -560));
    await takeShot(tester, app, '05_land');
  });
}
