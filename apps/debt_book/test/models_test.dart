import 'package:debt_book/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('الرصيد والمجاميع', () {
    final l = Ledger(people: [
      Person(id: 'a', name: 'أحمد'),
      Person(id: 'b', name: 'سالم'),
    ]);
    l.entries.addAll([
      Entry(id: '1', personId: 'a', kind: EntryKind.gave, amount: 100),
      Entry(id: '2', personId: 'a', kind: EntryKind.got, amount: 30),
      Entry(id: '3', personId: 'b', kind: EntryKind.got, amount: 50),
    ]);
    expect(l.balanceOf('a'), 70);
    expect(l.balanceOf('b'), -50);
    expect(l.totalToReceive, 70);
    expect(l.totalToPay, 50);
    l.removePerson('a');
    expect(l.entries.length, 1);
  });

  test('رقم واتساب', () {
    expect(whatsappNumber('0551234567'), '966551234567');
    expect(whatsappNumber('+971 50 123 4567'), '971501234567');
    expect(whatsappNumber('00213661234567'), '213661234567');
    expect(whatsappNumber(''), isNull);
  });

  test('JSON', () {
    final e = Entry(
        id: '1', personId: 'a', kind: EntryKind.gave, amount: 12.5, dueDate: DateTime(2027, 1, 5));
    final back = Entry.fromJson(e.toJson());
    expect(back.amount, 12.5);
    expect(back.dueDate, DateTime(2027, 1, 5));
    expect(back.kind, EntryKind.gave);
  });
}
