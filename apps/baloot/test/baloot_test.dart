import 'package:app_core/app_core.dart';
import 'package:baloot/baloot.dart';
import 'package:baloot/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('صن عادي: المشتري يكسب فيأخذ كل فريق نقاطه', () {
    final r = scoreHand(HandInput(mode: Mode.sun, buyer: 0, points0: 16, projects0: [Project.sira]));
    expect((r.score0, r.score1), (20, 10));
  });

  test('صن عادي: المشتري يخسر فيأخذ الخصم كل شيء', () {
    final r = scoreHand(HandInput(mode: Mode.sun, buyer: 0, points0: 10, projects1: [Project.fifty]));
    expect((r.score0, r.score1), (0, 26 + 10));
    expect(r.note, 'خسر المشتري');
  });

  test('حكم دبل: الفائز يأخذ 32 والمشاريع مضاعفة والبلوت 2', () {
    final r = scoreHand(HandInput(mode: Mode.hokum, dbl: Double.double, buyer: 1, points0: 5, projects1: [Project.sira, Project.baloot]));
    expect((r.score0, r.score1), (0, 32 + 4 + 2));
  });

  test('الكبوت والقهوة', () {
    expect(scoreHand(HandInput(mode: Mode.sun, kaboot: 1)).score1, 44);
    expect(scoreHand(HandInput(mode: Mode.hokum, kaboot: 0, dbl: Double.triple)).score0, 75);
    final g = scoreHand(HandInput(mode: Mode.hokum, dbl: Double.gahwa, buyer: 0, points0: 10));
    expect(g.gahwaWinner, 0);
  });

  test('التعادل يحتاج اختيار الفائز', () {
    final h = HandInput(mode: Mode.sun, buyer: 0, points0: 13);
    expect(scoreHand(h).tie, isTrue);
    h.tieWinner = 1;
    expect(scoreHand(h).score1, 26);
  });

  test('الفائز عند 152 والتعادل فوق الحد', () {
    final g = Game(names: ['لنا', 'لهم']);
    g.rounds.add(Round(150, 100));
    expect(g.winner, isNull);
    g.rounds.add(Round(10, 52));
    expect(g.winner, 0); // 160 مقابل 152: الأعلى يفوز
    final tie = Game(names: ['أ', 'ب'], rounds: [Round(160, 160)]);
    expect(tie.winner, isNull); // تعادل فوق الحد: جولة أخرى
  });

  testWidgets('بدء صكة وإضافة جولة يدوية', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ اللعب'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('جولة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إدخال يدوي'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '30');
    await tester.enterText(find.byType(TextField).at(1), '12');
    await tester.tap(find.text('أضف الجولة'));
    await tester.pumpAndSettle();
    expect(find.text('30'), findsWidgets);
    expect(Game.fromJson(store.readMap('current')!).totals, [30, 12]);
  });
}
