import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// خادم الحسابات الخاص (Cloudflare Workers + D1) على نطاق sebranov.com. لا يتوقف مع قلة الاستخدام.
const accountsServer = 'https://accounts.sebranov.com';

/// صفحة حذف الحساب على الويب (يطلبها Google Play).
const deleteAccountPage = '$accountsServer/delete';

/// الحساب بالإيميل، وحفظ بيانات التطبيق في نسخة واحدة لكل (مستخدم، تطبيق).
///
/// كلمة المرور لا تغادر الهاتف: نشتق منها مفتاحًا بـ PBKDF2-SHA256 (100000 دورة، الملح هو الإيميل)
/// ونرسل المفتاح فقط. البيانات تُضغط (gzip) قبل الرفع.
class CloudSync extends ChangeNotifier with WidgetsBindingObserver {
  CloudSync._();
  static final CloudSync instance = CloudSync._();

  /// يُستبدل في الاختبارات.
  @visibleForTesting
  Future<(int, Map<String, dynamic>)> Function(String method, String path, {Object? body, String? token})? transport;

  bool _ready = false;
  late String _app;
  Map<String, dynamic> Function()? _export;
  Future<void> Function(Map<String, dynamic>)? _import;
  Timer? _debounce;
  bool _pending = false;
  DateTime? lastSync;
  bool syncing = false;
  bool _restoring = false;
  String? _token;
  String? _email;
  SharedPreferences? _prefs;

  bool get enabled => _ready;
  bool get signedIn => _ready && _token != null;
  String? get email => signedIn ? _email : null;
  String get app => _app;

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
      _prefs = await SharedPreferences.getInstance();
      _token = _prefs!.getString('acct_token');
      _email = _prefs!.getString('acct_email');
      final ls = _prefs!.getInt('acct_last_sync');
      if (ls != null) lastSync = DateTime.fromMillisecondsSinceEpoch(ls);
      _ready = true;
      WidgetsBinding.instance.addObserver(this);
    } catch (e) {
      debugPrint('cloud init failed: $e');
    }
  }

  /// عند خروج المستخدم من التطبيق نرفع التغييرات المعلّقة فورًا.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _pending && signedIn) {
      _debounce?.cancel();
      upload();
    }
  }

  /// يستدعيه التطبيق بعد كل حفظ محلي.
  void changed() {
    if (!signedIn || _restoring) return;
    _pending = true;
    _schedule(const Duration(seconds: 15));
  }

  void _schedule(Duration d) {
    _debounce?.cancel();
    _debounce = Timer(d, () => upload());
  }

  /// يرجع null عند النجاح، أو رمز الخطأ (انظر [accountErrorText]).
  Future<String?> signUp(String email, String password) => _auth('/v1/signup', email, password);

  Future<String?> signIn(String email, String password) => _auth('/v1/signin', email, password);

  Future<String?> _auth(String path, String email, String password) => _guard(() async {
        final e = email.trim().toLowerCase();
        final key = await deriveAccountKey(e, password);
        final (s, j) = await _call('POST', path, body: {'email': e, 'key': key, 'app': _app});
        if (s != 200) return _code(s, j);
        await _setSession(j['token'] as String, (j['email'] as String?) ?? e);
        return null;
      });

  /// يرسل إلى الإيميل رمزًا من 6 أرقام (ورابطًا) لتغيير كلمة المرور.
  Future<String?> forgot(String email) => _guard(() async {
        final (s, j) = await _call('POST', '/v1/forgot', body: {'email': email.trim().toLowerCase(), 'app': _app});
        return s == 200 ? null : _code(s, j);
      });

  /// يغيّر كلمة المرور بالرمز الذي وصل بالإيميل، ثم يدخل مباشرة.
  Future<String?> resetWithCode(String email, String code, String newPassword) => _guard(() async {
        final e = email.trim().toLowerCase();
        final key = await deriveAccountKey(e, newPassword);
        final (s, j) = await _call('POST', '/v1/reset-code', body: {'email': e, 'code': code.trim(), 'key': key, 'app': _app});
        if (s != 200) return _code(s, j);
        await _setSession(j['token'] as String, (j['email'] as String?) ?? e);
        return null;
      });

  Future<void> signOut() async {
    _debounce?.cancel();
    _pending = false;
    final t = _token;
    await _setSession(null, null);
    if (t != null) unawaited(_call('POST', '/v1/signout', token: t).then((_) {}, onError: (_) {}));
  }

  /// يحذف الحساب وكل نسخه من الخادم (بيانات الهاتف تبقى).
  Future<String?> deleteAccount() => _guard(() async {
        final (s, j) = await _call('POST', '/v1/account/delete', token: _token);
        if (s != 200 && s != 401) return _code(s, j);
        await _setSession(null, null);
        return null;
      });

  /// النسخة المحفوظة في الحساب وتاريخها، أو null إن لم توجد. يرمي [CloudError] عند الفشل.
  Future<(Map<String, dynamic>, DateTime)?> fetch() async {
    final (s, j) = await _call('GET', '/v1/backup?app=$_app', token: _token);
    if (s == 404) return null;
    if (s != 200) throw CloudError(await _codeAsync(s, j));
    final raw = gzip.decode(base64.decode(j['data'] as String));
    final map = jsonDecode(utf8.decode(raw)) as Map<String, dynamic>;
    final at = DateTime.fromMillisecondsSinceEpoch((j['updated_at'] as num).toInt() * 1000);
    return (map, at);
  }

  Future<String?> upload() => _guard(() async {
        if (!signedIn || _export == null) return null;
        _debounce?.cancel();
        syncing = true;
        notifyListeners();
        final data = base64.encode(gzip.encode(utf8.encode(jsonEncode(_export!()))));
        final (s, j) = await _call('PUT', '/v1/backup?app=$_app', body: {'data': data}, token: _token);
        if (s == 429 && j['error'] == 'too_soon') {
          // حفظنا قبل ثوانٍ: نعيد المحاولة بعد قليل.
          _pending = true;
          _schedule(const Duration(seconds: 10));
          return null;
        }
        if (s != 200) {
          final code = await _codeAsync(s, j);
          if (code != 'unauthorized') _pending = true;
          return code;
        }
        _pending = false;
        lastSync = DateTime.now();
        await _prefs?.setInt('acct_last_sync', lastSync!.millisecondsSinceEpoch);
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

  Future<void> _setSession(String? token, String? email) async {
    _token = token;
    _email = email;
    if (token == null) {
      await _prefs?.remove('acct_token');
      await _prefs?.remove('acct_email');
      await _prefs?.remove('acct_last_sync');
      lastSync = null;
    } else {
      await _prefs?.setString('acct_token', token);
      await _prefs?.setString('acct_email', email ?? '');
    }
    notifyListeners();
  }

  String _code(int s, Map<String, dynamic> j) {
    final e = j['error'];
    if (e is String && e.isNotEmpty) return e;
    return 'server_$s';
  }

  /// مثل [_code]، ويخرج من الحساب إن رفض الخادم الجلسة (مثلًا بعد تغيير كلمة المرور من جهاز آخر).
  Future<String> _codeAsync(int s, Map<String, dynamic> j) async {
    final c = _code(s, j);
    if (c == 'unauthorized') await _setSession(null, null);
    return c;
  }

  Future<(int, Map<String, dynamic>)> _call(String method, String path, {Object? body, String? token}) {
    final t = transport;
    if (t != null) return t(method, path, body: body, token: token);
    return httpCall(method, path, body: body, token: token);
  }

  Future<String?> _guard(Future<String?> Function() f) async {
    try {
      return await f();
    } on CloudError catch (e) {
      return e.code;
    } catch (e) {
      return await classifyError(e);
    } finally {
      syncing = false;
      notifyListeners();
    }
  }
}

class CloudError implements Exception {
  CloudError(this.code);
  final String code;
  @override
  String toString() => code;
}

/// طلب HTTP إلى خادم الحسابات. يرجع (رمز الحالة، JSON).
Future<(int, Map<String, dynamic>)> httpCall(String method, String path, {Object? body, String? token}) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final req = await client.openUrl(method, Uri.parse('$accountsServer$path'));
    req.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (token != null) req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    if (body != null) {
      final bytes = utf8.encode(jsonEncode(body));
      req.headers.contentType = ContentType.json;
      req.contentLength = bytes.length;
      req.add(bytes);
    }
    final res = await req.close().timeout(const Duration(seconds: 25));
    final text = await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 25));
    Map<String, dynamic> j = {};
    try {
      final v = jsonDecode(text);
      if (v is Map<String, dynamic>) j = v;
    } catch (_) {}
    return (res.statusCode, j);
  } finally {
    client.close();
  }
}

/// يحوّل استثناء الاتصال إلى رمز يشرح السبب الحقيقي:
/// offline = الهاتف بلا إنترنت، server_unreachable = الإنترنت يعمل لكن الخادم لا يرد، timeout = بطء شديد.
Future<String> classifyError(Object e) async {
  if (e is TimeoutException) return 'timeout';
  if (e is SocketException || e is HandshakeException || e is HttpException) {
    try {
      final r = await InternetAddress.lookup('google.com').timeout(const Duration(seconds: 4));
      if (r.isNotEmpty) return 'server_unreachable';
    } catch (_) {}
    return 'offline';
  }
  debugPrint('cloud error: $e');
  return 'unknown';
}

/// نص الخطأ للمستخدم بالعربية أو الإنجليزية.
String accountErrorText(String code) {
  switch (code) {
    case 'invalid_login':
      return tr('الإيميل أو كلمة المرور غير صحيحة.', 'Wrong email or password.');
    case 'email_taken':
      return tr('هذا الإيميل مسجّل من قبل. سجّل الدخول بدل إنشاء حساب.', 'This email is already registered. Sign in instead.');
    case 'invalid_request':
      return tr('اكتب إيميلًا صحيحًا.', 'Enter a valid email.');
    case 'rate_limited':
      return tr('محاولات كثيرة. انتظر ربع ساعة ثم حاول.', 'Too many attempts. Wait 15 minutes and try again.');
    case 'unauthorized':
      return tr('انتهت جلستك. سجّل الدخول من جديد.', 'Your session ended. Please sign in again.');
    case 'too_large':
      return tr('بياناتك أكبر من حد النسخة على الخادم.', 'Your data is larger than the server copy limit.');
    case 'email_unavailable':
      return tr('إرسال الإيميل متوقف مؤقتًا. حاول لاحقًا.', 'Email sending is paused for now. Try later.');
    case 'email_failed':
      return tr('تعذّر إرسال الإيميل الآن. حاول بعد قليل.', 'Could not send the email now. Try again shortly.');
    case 'invalid_code':
      return tr('الرمز غير صحيح أو انتهت صلاحيته. اطلب رمزًا جديدًا.', 'Wrong or expired code. Ask for a new one.');
    case 'empty':
      return tr('لا توجد نسخة في الحساب بعد.', 'No copy in the account yet.');
    case 'offline':
      return tr('هاتفك غير متصل بالإنترنت. تحقق من الواي فاي أو البيانات.', 'Your phone is offline. Check Wi-Fi or mobile data.');
    case 'server_unreachable':
      return tr('الإنترنت يعمل لكن خادم الحسابات لا يرد الآن. حاول بعد قليل.', 'Your internet works but the account server is not answering. Try again shortly.');
    case 'timeout':
      return tr('الاتصال بطيء جدًا ولم يصل الرد. حاول مرة أخرى.', 'The connection is too slow. Try again.');
    default:
      if (code.startsWith('server_')) {
        return tr('مشكلة في خادم الحسابات (${code.substring(7)}). حاول بعد قليل.', 'Account server problem (${code.substring(7)}). Try again shortly.');
      }
      return tr('حدث خطأ غير متوقع. حاول مرة أخرى.', 'Something went wrong. Try again.');
  }
}

/// يشتق مفتاح الدخول من كلمة المرور (في خيط منفصل حتى لا تتجمد الشاشة).
Future<String> deriveAccountKey(String email, String password) =>
    compute(_deriveEntry, [email.trim().toLowerCase(), password]);

String _deriveEntry(List<String> a) => deriveAccountKeySync(a[0], a[1]);

/// PBKDF2-HMAC-SHA256، 100000 دورة، 32 بايت، الملح "bilalapps-accounts-v1:" + الإيميل. يطابق صفحات الخادم.
String deriveAccountKeySync(String email, String password, {int iterations = 100000}) =>
    base64.encode(pbkdf2Sha256(utf8.encode(password), utf8.encode('bilalapps-accounts-v1:$email'), iterations, 32));

List<int> pbkdf2Sha256(List<int> password, List<int> salt, int iterations, int length) {
  final hmac = Hmac(sha256, password);
  final out = <int>[];
  var block = 1;
  while (out.length < length) {
    final first = [...salt, (block >> 24) & 255, (block >> 16) & 255, (block >> 8) & 255, block & 255];
    var u = hmac.convert(first).bytes;
    final t = List<int>.from(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var k = 0; k < t.length; k++) {
        t[k] ^= u[k];
      }
    }
    out.addAll(t);
    block++;
  }
  return out.sublist(0, length);
}
