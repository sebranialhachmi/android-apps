import 'package:app_core/app_core.dart';

import 'models.dart';

class SubsStore {
  SubsStore(this._s);
  final LocalStore _s;

  List<Subscription> load() {
    final out = <Subscription>[];
    for (final j in _s.readList('subs')) {
      try {
        out.add(Subscription.fromJson(j));
      } catch (_) {}
    }
    return out;
  }

  Future<void> save(List<Subscription> subs) =>
      _s.writeList('subs', subs.map((e) => e.toJson()).toList());

  String get currency => _s.getString('currency') ?? 'ر.س';
  Future<void> setCurrency(String c) => _s.setString('currency', c);
}
