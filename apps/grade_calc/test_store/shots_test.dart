// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لحاسبة المعدل. التشغيل: flutter test test_store
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grade_calc/config.dart';
import 'package:grade_calc/grades.dart' show bacStreams, bacSubjects, bemSubjects, Course, Subject;
import 'package:grade_calc/pages/root_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'grade_calc';

String enc(List<Map<String, dynamic>> l) => jsonEncode(l);

Map<String, Object> seed() {
  final bac = bacSubjects(bacStreams.firstWhere((s) => s.id == 'sci'));
  const bacNotes = [16.5, 15.0, 17.25, 14.0, 13.5, 15.0, 12.75, 11.5, 16.0, 18.0];
  for (var i = 0; i < bacNotes.length; i++) {
    bac[i].note = bacNotes[i];
  }
  final bem = bemSubjects();
  const bemNotes = [15.5, 17.0, 13.0, 14.5, 16.0, 18.0, 15.0, 14.0, 17.0, 18.5];
  for (var i = 0; i < bemNotes.length; i++) {
    bem[i].note = bemNotes[i];
  }
  bem.firstWhere((s) => s.name == 'التربية التشكيلية').note = 16;
  bem.firstWhere((s) => s.name == 'التربية الموسيقية').note = 14;
  final term = [
    Subject('اللغة العربية', 5, note: 14.75),
    Subject('الرياضيات', 4, note: 16.5),
    Subject('اللغة الفرنسية', 3, note: 12.0),
    Subject('التاريخ والجغرافيا', 3, note: 13.25),
    Subject('اللغة الإنجليزية', 2, note: 15.0),
    Subject('العلوم الطبيعية', 2, note: 17.0),
    Subject('العلوم الفيزيائية', 2, note: 15.5),
  ];
  final gpa = [
    Course(name: 'التفاضل والتكامل', hours: 4, grade: 'A'),
    Course(name: 'الفيزياء العامة', hours: 3, grade: 'B+'),
    Course(name: 'البرمجة 1', hours: 3, grade: 'A+'),
    Course(name: 'مهارات الاتصال', hours: 2, grade: 'B'),
    Course(name: 'الكيمياء العامة', hours: 3, grade: 'A'),
  ];
  return {
    'app_core.onboarded.v1': true,
    'app_core.theme': 'light',
    'app_core.lang': 'ar',
    'bac_stream': 'sci',
    'bac_sci': enc(bac.map((e) => e.toJson()).toList()),
    'bem': enc(bem.map((e) => e.toJson()).toList()),
    'bem_annual': '14.8',
    'term': enc(term.map((e) => e.toJson()).toList()),
    'gpa': enc(gpa.map((e) => e.toJson()).toList()),
    'gpa_five': true,
    'gpa_prev': jsonEncode({'g': 4.52, 'h': 30}),
    'tab': 0,
  };
}

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    // Tajawal نفسه مع رمز القلم (✎) الذي يظهر بجانب المعامل، لأن بيئة الاختبار لا تملك خطوط النظام
    // التي تعرضه في الهاتف. يُحمَّل قبل الخطوط العامة فيُختار للوزن العادي.
    final bytes = File('test_store/fonts/Tajawal-Regular-pencil.ttf').readAsBytesSync();
    for (final fam in ['packages/app_core/Tajawal', 'Tajawal']) {
      await (FontLoader(fam)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
    }
    await loadStoreFonts();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    SharedPreferences.setMockInitialValues(seed());
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: RootPage(store: store))));
    await tester.pumpAndSettle();
    await precacheAll(tester);
    await takeShot(tester, app, '01_bac');

    Future<void> tab(String label) async {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
      await tester.pumpAndSettle();
    }

    await tab('البيام');
    await takeShot(tester, app, '02_bem');
    await tab('الفصل');
    await takeShot(tester, app, '03_term');
    await tester.tap(find.text('احسب معدل مادة من الفروض والاختبار'));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    final fields = find.descendant(of: sheet, matching: find.byType(TextFormField));
    for (final (i, v) in [(0, '15'), (1, '13.5'), (2, '16'), (3, '14.5')]) {
      await tester.enterText(fields.at(i), v);
      await tester.pump();
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await takeShot(tester, app, '05_subject');
    await tester.tapAt(const Offset(200, 60));
    await tester.pumpAndSettle();
    await tab('الجامعة');
    await takeShot(tester, app, '04_gpa');
  });
}
