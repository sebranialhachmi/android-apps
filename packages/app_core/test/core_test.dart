import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('قراءة الأرقام العربية والفواصل', () {
    expect(Fmt.parse('١٢٣'), 123);
    expect(Fmt.parse('1,250.5'), 1250.5);
    expect(Fmt.parse('٣٫٥'), 3.5);
    expect(Fmt.parse('abc'), isNull);
  });

  test('رقم التذكير ثابت وموجب', () {
    expect(Reminders.idFor('abc'), Reminders.idFor('abc'));
    expect(Reminders.idFor('abc'), isNot(Reminders.idFor('abd')));
    expect(Reminders.idFor('x') >= 0, isTrue);
  });
}
