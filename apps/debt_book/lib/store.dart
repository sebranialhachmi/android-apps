import 'package:app_core/app_core.dart';

import 'models.dart';

class LedgerStore {
  LedgerStore(this._s);
  final LocalStore _s;

  Ledger load() {
    final people = <Person>[];
    final entries = <Entry>[];
    for (final j in _s.readList('people')) {
      try {
        people.add(Person.fromJson(j));
      } catch (_) {}
    }
    for (final j in _s.readList('entries')) {
      try {
        entries.add(Entry.fromJson(j));
      } catch (_) {}
    }
    return Ledger(people: people, entries: entries);
  }

  Future<void> save(Ledger l) async {
    await _s.writeList('people', l.people.map((p) => p.toJson()).toList());
    await _s.writeList('entries', l.entries.map((e) => e.toJson()).toList());
  }

  String get currency => _s.getString('currency') ?? 'ر.س';
  Future<void> setCurrency(String c) => _s.setString('currency', c);
}
