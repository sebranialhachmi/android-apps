import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

class Scan {
  Scan({required this.raw, required this.at, this.format = 'QR', this.fav = false, this.created = false});
  final String raw;
  final DateTime at;
  final String format;
  bool fav;

  /// رمز أنشأه المستخدم (وليس ممسوحًا).
  final bool created;

  Map<String, dynamic> toJson() => {'r': raw, 'a': at.millisecondsSinceEpoch, 'f': format, 'v': fav, 'c': created};
  static Scan fromJson(Map<String, dynamic> j) => Scan(
        raw: j['r'] as String? ?? '',
        at: DateTime.fromMillisecondsSinceEpoch(j['a'] as int? ?? 0),
        format: j['f'] as String? ?? 'QR',
        fav: j['v'] as bool? ?? false,
        created: j['c'] as bool? ?? false,
      );
}

class History extends ChangeNotifier {
  History(this.store) {
    items = store.readList('history').map(Scan.fromJson).toList();
  }
  final LocalStore store;
  late List<Scan> items;
  bool saveHistory = true;

  Future<void> _save() async {
    await store.writeList('history', items.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  void add(Scan s) {
    // لا نكرر نفس الرمز الممسوح للتو.
    if (items.isNotEmpty && items.first.raw == s.raw && s.at.difference(items.first.at).inSeconds.abs() < 10) return;
    items.insert(0, s);
    if (items.length > 500) items = items.take(500).toList();
    _save();
  }

  void remove(Scan s) {
    items.remove(s);
    _save();
  }

  void toggleFav(Scan s) {
    s.fav = !s.fav;
    _save();
  }

  void clear({bool keepFav = true}) {
    items = keepFav ? items.where((e) => e.fav).toList() : [];
    _save();
  }
}
