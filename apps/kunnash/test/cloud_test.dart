import 'dart:convert';
import 'dart:io';

import 'package:cloud_sync/cloud_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// خادم وهمي في الذاكرة يتصرف مثل accounts.sebranov.com.
class FakeServer {
  final users = <String, String>{};
  final sessions = <String, String>{};
  final backups = <String, String>{};
  int n = 0;

  Future<(int, Map<String, dynamic>)> call(String method, String path, {Object? body, String? token}) async {
    final b = (body as Map?)?.cast<String, dynamic>() ?? {};
    final user = token == null ? null : sessions[token];
    if (path == '/v1/signup') {
      if (users.containsKey(b['email'])) return (409, {'error': 'email_taken'});
      users[b['email'] as String] = b['key'] as String;
      final t = 'tok${n++}';
      sessions[t] = b['email'] as String;
      return (200, {'token': t, 'email': b['email']});
    }
    if (path == '/v1/signin') {
      if (users[b['email']] != b['key']) return (401, {'error': 'invalid_login'});
      final t = 'tok${n++}';
      sessions[t] = b['email'] as String;
      return (200, {'token': t, 'email': b['email']});
    }
    if (path.startsWith('/v1/backup')) {
      if (user == null) return (401, {'error': 'unauthorized'});
      if (method == 'PUT') {
        backups[user] = b['data'] as String;
        return (200, {'ok': true, 'updated_at': 1800000000});
      }
      final d = backups[user];
      return d == null ? (404, <String, dynamic>{'error': 'not_found'}) : (200, {'data': d, 'updated_at': 1800000000});
    }
    if (path == '/v1/signout') return (200, {'ok': true});
    if (path == '/v1/account/delete') {
      users.remove(user);
      backups.remove(user);
      return (200, {'ok': true});
    }
    return (404, {'error': 'not_found'});
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('PBKDF2-SHA256 يطابق المعيار (RFC 7914)', () {
    final out = pbkdf2Sha256(utf8.encode('passwd'), utf8.encode('salt'), 1, 64);
    expect(out.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
        '55ac046e56e3089fec1691c22544b605f94185216dde0465e68b9d57c20dacbc49ca9cccf179b645991664b39d77ef317c71b845b1e30bd509112041d3a19783');
  });

  test('مفتاح الدخول يطابق صفحات الخادم (Node/WebCrypto)', () {
    expect(deriveAccountKeySync('test@example.com', 'كلمة سر 123'), '66yi/2aqIBVcxU6SvUWAxafVVXPViHxNvWvU/dJG9t0=');
  });

  test('إنشاء حساب، حفظ، دخول من هاتف آخر، استرجاع، حذف', () async {
    SharedPreferences.setMockInitialValues({});
    final server = FakeServer();
    var data = <String, dynamic>{'name': 'بلال', 'items': [1, 2, 3]};
    Map<String, dynamic>? imported;
    final c = CloudSync.instance..transport = server.call;
    await c.init(app: 'kunnash', exportData: () => data, importData: (m) async => imported = m);

    expect(await c.signUp('Me@Test.com ', 'password123'), isNull);
    expect(c.signedIn, isTrue);
    expect(c.email, 'me@test.com');
    expect(await c.signUp('me@test.com', 'password123'), 'email_taken');
    expect(await c.upload(), isNull);
    expect(c.lastSync, isNotNull);

    await c.signOut();
    expect(c.signedIn, isFalse);
    expect(await c.signIn('me@test.com', 'wrong-pass'), 'invalid_login');
    expect(await c.signIn('me@test.com', 'password123'), isNull);
    data = {};
    expect(await c.restore(), isNull);
    expect(imported, {'name': 'بلال', 'items': [1, 2, 3]});

    expect(await c.deleteAccount(), isNull);
    expect(c.signedIn, isFalse);
    expect(await c.signIn('me@test.com', 'password123'), 'invalid_login');
  });

  test('الجلسة المرفوضة تُخرج المستخدم، والخادم المعطل له رسالة واضحة', () async {
    final c = CloudSync.instance;
    c.transport = (m, p, {body, token}) async => (200, <String, dynamic>{'token': 'x', 'email': 'a@b.co'});
    await c.signIn('a@b.co', 'password123');
    c.transport = (m, p, {body, token}) async => (401, <String, dynamic>{'error': 'unauthorized'});
    expect(await c.upload(), 'unauthorized');
    expect(c.signedIn, isFalse);
    c.transport = (m, p, {body, token}) async => (502, <String, dynamic>{});
    expect(await c.signIn('a@b.co', 'password123'), 'server_502');
    c.transport = (m, p, {body, token}) async => throw const SocketException('Failed host lookup');
    final code = await c.signIn('a@b.co', 'password123');
    expect(['offline', 'server_unreachable'], contains(code));
    expect(accountErrorText('server_502'), contains('502'));
  });
}
