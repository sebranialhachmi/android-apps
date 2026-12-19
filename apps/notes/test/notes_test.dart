import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes/notes.dart';
import 'package:notes/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<NotesStore> fresh() async {
  SharedPreferences.setMockInitialValues({});
  LocalStore.resetForTests();
  return NotesStore(await LocalStore.open());
}

void main() {
  test('الحفظ والترتيب والبحث والحذف', () async {
    final s = await fresh();
    final a = s.create()..title = 'تسوق';
    s.upsert(a);
    final b = s.create(isList: true)..items = [CheckItem('خبز'), CheckItem('حليب', done: true)];
    s.upsert(b);
    final empty = s.create();
    s.upsert(empty);
    expect(s.notes.length, 2);
    s.togglePin(a);
    expect(s.sorted().first.title, 'تسوق');
    expect(s.sorted(query: 'حليب').single.id, b.id);
    expect(b.plain, contains('☑ حليب'));
    expect(b.doneCount, 1);
    final again = NotesStore(s.store);
    expect(again.notes.length, 2);
    s.remove(a);
    expect(s.notes.length, 1);
    s.restore(a);
    expect(s.notes.length, 2);
  });

  testWidgets('كتابة ملاحظة جديدة تظهر في القائمة', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final s = await fresh();
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: HomePage(notes: s))));
    await tester.pumpAndSettle();
    expect(find.text('لا توجد ملاحظات بعد'), findsOneWidget);
    await tester.tap(find.text('ملاحظة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'أفكار');
    await tester.enterText(find.byType(TextField).at(1), 'تطبيق جديد');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(s.notes.single.title, 'أفكار');
    expect(find.text('أفكار'), findsOneWidget);
    await tester.tap(find.byTooltip('قائمة مهام'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'خبز');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(s.notes.length, 2);
    expect(find.text('0 من 1 منجزة'), findsOneWidget);
  });
}
