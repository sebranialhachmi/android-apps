// يجرب كود التطبيق نفسه مع الخادم الحقيقي accounts.sebranov.com: إنشاء حساب، حفظ، دخول، استرجاع، حذف.
// لا يعمل إلا عند تشغيله بـ: flutter test --dart-define=LIVE_ACCOUNTS=true test/live_server_test.dart
import 'dart:io';

import 'package:cloud_sync/cloud_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const live = bool.fromEnvironment('LIVE_ACCOUNTS');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // بيئة الاختبار تمنع الإنترنت افتراضيًا؛ نعيد الاتصال الحقيقي.
  HttpOverrides.global = null;

  test('حساب حقيقي على الخادم من البداية للنهاية', () async {
    SharedPreferences.setMockInitialValues({});
    final email = 'ci-${DateTime.now().millisecondsSinceEpoch}@test.sebranov.com';
    final data = <String, dynamic>{'profile': {'name': 'اختبار'}, 'txns': List.generate(200, (i) => {'id': i, 'amount': i * 2.5})};
    Map<String, dynamic>? got;
    final c = CloudSync.instance;
    await c.init(app: 'kunnash', exportData: () => data, importData: (m) async => got = m);

    expect(await c.signUp(email, 'live-test-pass-1'), isNull, reason: 'signup');
    expect(await c.upload(), isNull, reason: 'upload');
    await c.signOut();
    expect(await c.signIn(email, 'wrong-password'), 'invalid_login');
    expect(await c.signIn(email, 'live-test-pass-1'), isNull, reason: 'signin');
    expect(await c.restore(), isNull, reason: 'restore');
    expect(got!['profile'], {'name': 'اختبار'});
    expect((got!['txns'] as List).length, 200);
    expect(await c.deleteAccount(), isNull, reason: 'delete');
    expect(await c.signIn(email, 'live-test-pass-1'), 'invalid_login');
  }, skip: live ? false : 'يعمل فقط مع LIVE_ACCOUNTS=true', timeout: const Timeout(Duration(minutes: 2)));
}
