import 'package:app_core/app_core.dart';

import 'games.dart';

/// حفظ الصكة الحالية وسجل الصكات السابقة على الجهاز.
class MatchStore {
  MatchStore(this._store);
  final LocalStore _store;

  static const _currentKey = 'current_match';
  static const _historyKey = 'history';
  static const _maxHistory = 100;

  Match? loadCurrent() {
    final j = _store.readMap(_currentKey);
    if (j == null) return null;
    try {
      return Match.fromJson(j);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCurrent(Match? m) => _store.writeMap(_currentKey, m?.toJson());

  List<Match> loadHistory() {
    final out = <Match>[];
    for (final j in _store.readList(_historyKey)) {
      try {
        out.add(Match.fromJson(j));
      } catch (_) {}
    }
    return out;
  }

  Future<void> addToHistory(Match m) async {
    final list = loadHistory()..removeWhere((e) => e.id == m.id);
    list.insert(0, m);
    await _store.writeList(
        _historyKey, list.take(_maxHistory).map((e) => e.toJson()).toList());
  }

  Future<void> deleteFromHistory(String id) async {
    final list = loadHistory()..removeWhere((e) => e.id == id);
    await _store.writeList(_historyKey, list.map((e) => e.toJson()).toList());
  }
}
