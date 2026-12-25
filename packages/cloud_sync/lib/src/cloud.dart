import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// خادم الحسابات المشترك. المفتاح عام (publishable) والحماية في قواعد قاعدة البيانات:
/// كل مستخدم يرى صفوفه فقط في جدول app_backups.
const cloudUrl = 'https://ypdnvnhxasormgujzdmb.supabase.co';
const cloudKey = 'sb_publishable_rOE4u8Rm7rLy0HiSf8Wvqw_op-H33pC';

/// الحساب بالإيميل، وحفظ بيانات التطبيق في صف واحد لكل (مستخدم، تطبيق).
/// الصفحة التي تفتح بعد الضغط على رابط تأكيد الإيميل.
const confirmedPage = 'https://sebranialhachmi.github.io/confirmed.html';

class CloudSync extends ChangeNotifier {
  CloudSync._();
  static final CloudSync instance = CloudSync._();

  bool _ready = false;
  late String _app;
  Map<String, dynamic> Function()? _export;
  Future<void> Function(Map<String, dynamic>)? _import;
  Timer? _debounce;
  DateTime? lastSync;
  bool syncing = false;
  bool _restoring = false;

  bool get enabled => _ready;
  SupabaseClient get _c => Supabase.instance.client;
  User? get user => _ready ? _c.auth.currentUser : null;
  bool get signedIn => user != null;
  String? get email => user?.email;

  /// [app] اسم ثابت للتطبيق (مثل car_care). [exportData] يعطي كل البيانات، و[importData] يستبدلها.
  Future<void> init({
    required String app,
    required Map<String, dynamic> Function() exportData,
    required Future<void> Function(Map<String, dynamic>) importData,
  }) async {
    _app = app;
    _export = exportData;
    _import = importData;
    try {
      await Supabase.initialize(url: cloudUrl, anonKey: cloudKey);
      _ready = true;
      _c.auth.onAuthStateChange.listen((_) => notifyListeners());
    } catch (e) {
      debugPrint('cloud init failed: $e');
    }
  }

  /// يستدعيه التطبيق بعد كل حفظ محلي.
  void changed() {
    if (!signedIn || _restoring) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 3), () => upload());
  }

  /// يرجع null عند النجاح، أو 'confirm' إن احتاج تأكيد الإيميل، أو رسالة الخطأ.
  Future<String?> signUp(String email, String password) => _guard(() async {
        final r = await _c.auth.signUp(email: email.trim(), password: password, emailRedirectTo: confirmedPage);
        return r.session == null ? 'confirm' : null;
      });

  /// يرسل رسالة تأكيد الإيميل (الرابط) من جديد.
  Future<String?> resendLink(String email) => _guard(() async {
        await _c.auth.resend(type: OtpType.signup, email: email.trim(), emailRedirectTo: confirmedPage);
        return null;
      });

  Future<String?> signIn(String email, String password) => _guard(() async {
        await _c.auth.signInWithPassword(email: email.trim(), password: password);
        return null;
      });

  Future<void> signOut() async {
    _debounce?.cancel();
    await _c.auth.signOut();
    notifyListeners();
  }

  /// يحذف الحساب وكل نسخه من الخادم (بيانات الهاتف تبقى).
  Future<String?> deleteAccount() => _guard(() async {
        await _c.rpc('delete_my_account');
        await _c.auth.signOut();
        return null;
      });

  Future<(Map<String, dynamic>, DateTime)?> fetch() async {
    final row = await _c.from('app_backups').select('data, updated_at').eq('user_id', user!.id).eq('app', _app).maybeSingle();
    if (row == null) return null;
    return (Map<String, dynamic>.from(row['data'] as Map), DateTime.parse(row['updated_at'] as String).toLocal());
  }

  Future<String?> upload() => _guard(() async {
        if (!signedIn || _export == null) return null;
        syncing = true;
        notifyListeners();
        await _c.from('app_backups').upsert({
          'user_id': user!.id,
          'app': _app,
          'data': _export!(),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        });
        lastSync = DateTime.now();
        return null;
      });

  Future<String?> restore() => _guard(() async {
        final got = await fetch();
        if (got == null) return 'empty';
        _restoring = true;
        try {
          await _import!(got.$1);
        } finally {
          _restoring = false;
        }
        lastSync = DateTime.now();
        return null;
      });

  Future<String?> _guard(Future<String?> Function() f) async {
    try {
      return await f();
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    } finally {
      syncing = false;
      notifyListeners();
    }
  }
}
