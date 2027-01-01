import 'package:cloud_sync/cloud_sync.dart';
import 'package:flutter/foundation.dart';

import 'app_data.dart';

export 'package:cloud_sync/cloud_sync.dart' show CloudError, accountErrorText, classifyError, deleteAccountPage;

/// الحساب بالإيميل وحفظ بيانات كنّاش على خادم الحسابات (Cloudflare)، حتى تبقى عند تغيير الهاتف.
/// طبقة رقيقة فوق CloudSync المشتركة مع بقية التطبيقات.
class Cloud extends ChangeNotifier {
  Cloud._() {
    _s.addListener(notifyListeners);
  }
  static final Cloud instance = Cloud._();

  CloudSync get _s => CloudSync.instance;
  AppData? _data;

  bool get enabled => _s.enabled;
  bool get signedIn => _s.signedIn;
  String? get email => _s.email;
  bool get syncing => _s.syncing;
  DateTime? get lastSync => _s.lastSync;

  Future<void> init(AppData data) async {
    _data = data;
    await _s.init(app: 'kunnash', exportData: data.exportMap, importData: data.importMap);
    data.onSaved = _s.changed;
  }

  Future<String?> signUp(String email, String password) => _s.signUp(email, password);
  Future<String?> signIn(String email, String password) => _s.signIn(email, password);
  Future<String?> forgot(String email) => _s.forgot(email);
  Future<String?> resetWithCode(String email, String code, String pw) => _s.resetWithCode(email, code, pw);
  Future<void> signOut() => _s.signOut();
  Future<String?> deleteAccount() => _s.deleteAccount();
  Future<(Map<String, dynamic>, DateTime)?> fetch() => _s.fetch();
  Future<String?> upload() => _s.upload();

  Future<String?> restore() async {
    final d = _data;
    if (d == null) return 'unknown';
    d.onSaved = null; // لا نرفع النسخة التي استرجعناها للتو
    try {
      return await _s.restore();
    } finally {
      d.onSaved = _s.changed;
    }
  }
}
