import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import 'app_data.dart';

/// الحساب بالإيميل وحفظ البيانات على الخادم، حتى تبقى عند تغيير الهاتف.
/// كل مستخدم له صف واحد في جدول kunnash_backups، وقواعد قاعدة البيانات تمنع غيره من قراءته.
class Cloud extends ChangeNotifier {
  Cloud._();
  static final Cloud instance = Cloud._();

  bool _ready = false;
  AppData? _data;
  Timer? _debounce;
  DateTime? lastSync;
  bool syncing = false;
  String? lastError;

  bool get enabled => cloudEnabled && _ready;
  SupabaseClient get _c => Supabase.instance.client;
  User? get user => enabled ? _c.auth.currentUser : null;
  bool get signedIn => user != null;
  String? get email => user?.email;

  Future<void> init(AppData data) async {
    _data = data;
    if (!cloudEnabled) return;
    try {
      await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
      _ready = true;
      data.onSaved = _scheduleUpload;
      _c.auth.onAuthStateChange.listen((_) => notifyListeners());
    } catch (e) {
      debugPrint('cloud init failed: $e');
    }
  }

  void _scheduleUpload() {
    if (!signedIn) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 3), () => upload());
  }

  /// يرجع null عند النجاح، أو رسالة الخطأ.
  Future<String?> signUp(String email, String password) => _guard(() async {
        final r = await _c.auth.signUp(email: email.trim(), password: password);
        if (r.session == null) return 'confirm';
        return null;
      });

  /// يتحقق من الرمز الذي وصل إلى الإيميل بعد إنشاء الحساب.
  Future<String?> verifyCode(String email, String code) => _guard(() async {
        await _c.auth.verifyOTP(email: email.trim(), token: code.trim(), type: OtpType.signup);
        return null;
      });

  /// يرسل رمز التحقق من جديد.
  Future<String?> resendCode(String email) => _guard(() async {
        await _c.auth.resend(type: OtpType.signup, email: email.trim());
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

  /// يحذف بيانات الحساب والحساب نفسه من الخادم (بيانات الهاتف تبقى).
  Future<String?> deleteAccount() => _guard(() async {
        await _c.rpc('delete_my_account');
        await _c.auth.signOut();
        return null;
      });

  /// النسخة المحفوظة في الحساب وتاريخها، أو null إن لم توجد.
  Future<(Map<String, dynamic>, DateTime)?> fetch() async {
    final row = await _c.from('kunnash_backups').select('data, updated_at').eq('user_id', user!.id).maybeSingle();
    if (row == null) return null;
    return (Map<String, dynamic>.from(row['data'] as Map), DateTime.parse(row['updated_at'] as String).toLocal());
  }

  Future<String?> upload() => _guard(() async {
        final d = _data;
        if (d == null || !signedIn) return null;
        syncing = true;
        notifyListeners();
        await _c.from('kunnash_backups').upsert({
          'user_id': user!.id,
          'data': d.exportMap(),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        });
        lastSync = DateTime.now();
        return null;
      });

  Future<String?> restore() => _guard(() async {
        final got = await fetch();
        if (got == null) return 'empty';
        _data!.onSaved = null; // لا نرفع النسخة التي استرجعناها للتو
        await _data!.importMap(got.$1);
        _data!.onSaved = _scheduleUpload;
        lastSync = DateTime.now();
        return null;
      });

  Future<String?> _guard(Future<String?> Function() f) async {
    try {
      lastError = null;
      return await f();
    } on AuthException catch (e) {
      return lastError = e.message;
    } catch (e) {
      return lastError = e.toString();
    } finally {
      syncing = false;
      notifyListeners();
    }
  }
}
