import 'package:app_core/app_core.dart';

import 'models.dart';

class GroupStore {
  GroupStore(this._s);
  final LocalStore _s;

  List<Group> load() => [for (final m in _s.readList('groups')) Group.fromJson(m)];
  Future<void> save(List<Group> groups) => _s.writeList('groups', [for (final g in groups) g.toJson()]);
}
