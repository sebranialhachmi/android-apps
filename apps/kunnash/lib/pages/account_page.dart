import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/cloud.dart';

/// الحساب بالإيميل: إنشاء حساب، الدخول، المزامنة، الخروج، وحذف الحساب.
class AccountPage extends StatefulWidget {
  const AccountPage({super.key, required this.data, this.fromSetup = false, this.startSignUp, this.popWhenDone = false});
  final AppData data;

  /// يفتح على إنشاء حساب (true) أو الدخول (false). الافتراضي حسب fromSetup.
  final bool? startSignUp;

  /// يرجع للصفحة السابقة بعد إنشاء الحساب والتحقق (من شاشة البداية).
  final bool popWhenDone;

  /// فُتحت من شاشة الإعداد الأولى (هاتف جديد): بعد الدخول نسترجع البيانات مباشرة.
  final bool fromSetup;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _signUp = false;
  bool _busy = false;
  bool _hide = true;

  Cloud get c => Cloud.instance;

  @override
  void initState() {
    super.initState();
    _signUp = widget.startSignUp ?? !widget.fromSetup;
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  String _msg(String e) {
    final l = e.toLowerCase();
    if (l.contains('invalid login')) return tr('الإيميل أو كلمة المرور غير صحيحة.', 'Wrong email or password.');
    if (l.contains('already registered') || l.contains('already exists')) {
      return tr('هذا الإيميل مسجّل من قبل. سجّل الدخول بدل إنشاء حساب.', 'This email is already registered. Sign in instead.');
    }
    if (l.contains('password should be')) return tr('كلمة المرور قصيرة: 8 أحرف على الأقل.', 'Password too short: at least 8 characters.');
    if (l.contains('not confirmed')) return tr('أكّد إيميلك أولًا من الرسالة التي وصلتك.', 'Confirm your email first from the message you received.');
    if (l.contains('rate limit')) return tr('محاولات كثيرة. حاول بعد قليل.', 'Too many attempts. Try again shortly.');
    if (l.contains('socket') || l.contains('network') || l.contains('failed host')) return tr('لا يوجد إنترنت.', 'No internet connection.');
    return e;
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    // الحساب الجديد يحتاج 8 أحرف على الأقل. تسجيل الدخول يقبل 6 حتى لا يُقفل من سجّل قبل هذا التعديل.
    final minLen = _signUp ? 8 : 6;
    if (!email.contains('@') || _pass.text.length < minLen) {
      showSnack(context, tr('اكتب إيميلًا صحيحًا وكلمة مرور من $minLen أحرف على الأقل.', 'Enter a valid email and a password of $minLen+ characters.'));
      return;
    }
    setState(() => _busy = true);
    final err = _signUp ? await c.signUp(email, _pass.text) : await c.signIn(email, _pass.text);
    if (!mounted) return;
    if (err == 'confirm' || (err != null && err.toLowerCase().contains('not confirmed'))) {
      setState(() => _busy = false);
      // تسجيل دخول بإيميل لم يتأكد بعد: نعيد إرسال رابط التأكيد.
      if (err != 'confirm') await c.resendLink(email);
      if (!mounted) return;
      final ok = await _waitForLink(email);
      if (!ok || !mounted) return;
    } else if (err != null) {
      setState(() => _busy = false);
      showSnack(context, _msg(err));
      return;
    }
    setState(() => _busy = true);
    await _afterSignIn();
    if (mounted) setState(() => _busy = false);
    if (widget.popWhenDone && mounted && c.signedIn) Navigator.pop(context);
  }

  /// نافذة التأكيد: المستخدم يفتح الإيميل ويضغط الرابط، ثم يرجع ويضغط «أكّدت إيميلي».
  Future<bool> _waitForLink(String email) async {
    var busy = false;
    String? error;
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(tr('أكّد إيميلك', 'Confirm your email')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr(
                'أرسلنا رسالة إلى $email. افتحها واضغط الرابط الذي فيها، ثم ارجع هنا واضغط «أكّدت إيميلي». إن لم تجدها فابحث في الرسائل غير المرغوب فيها (Spam).',
                'We sent a message to $email. Open it and tap the link inside, then come back and tap "I confirmed". If you can\'t find it, check your Spam folder.',
              )),
              if (error != null) ...[
                const SizedBox(height: 10),
                Text(error!, style: TextStyle(color: Theme.of(ctx).colorScheme.error, fontWeight: FontWeight.w600)),
              ],
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: busy
                      ? null
                      : () async {
                          final e = await c.resendLink(email);
                          if (ctx.mounted) set(() => error = e == null ? null : _msg(e));
                          if (e == null && mounted) showSnack(context, tr('أرسلنا الرسالة من جديد', 'We sent the message again'));
                        },
                  child: Text(tr('لم تصلني الرسالة: أعد الإرسال', 'No message? Send again')),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: busy ? null : () => Navigator.pop(ctx, false), child: Text(tr('لاحقًا', 'Later'))),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      set(() => busy = true);
                      final e = await c.signIn(email, _pass.text);
                      if (!ctx.mounted) return;
                      if (e == null) {
                        Navigator.pop(ctx, true);
                      } else {
                        set(() {
                          busy = false;
                          error = e.toLowerCase().contains('not confirmed')
                              ? tr('لم يتأكد الإيميل بعد. اضغط الرابط في الرسالة أولًا.', 'Not confirmed yet. Tap the link in the message first.')
                              : _msg(e);
                        });
                      }
                    },
              child: Text(tr('أكّدت إيميلي', 'I confirmed')),
            ),
          ],
        ),
      ),
    );
    if (ok == true && mounted) showSnack(context, tr('تم تأكيد إيميلك، حسابك جاهز.', 'Email confirmed, your account is ready.'));
    return ok == true;
  }

  /// بعد الدخول: إن وُجدت نسخة في الحساب نسأل هل نسترجعها، وإلا نرفع بيانات الهاتف.
  Future<void> _afterSignIn() async {
    final d = widget.data;
    final remote = await c.fetch().catchError((_) => null);
    if (!mounted) return;
    if (remote == null) {
      if (d.isSetUp) await c.upload();
      if (mounted) showSnack(context, tr('تم. بياناتك تُحفظ في حسابك تلقائيًا.', 'Done. Your data now saves to your account.'));
      return;
    }
    final restore = widget.fromSetup || !d.hasRecords
        ? true
        : await confirmDialog(
            context,
            title: tr('وجدنا بيانات في حسابك', 'We found data in your account'),
            message: tr(
              'آخر حفظ: ${_when(remote.$2)}. هل تسترجعها؟ ستحل محل بيانات هذا الهاتف. إن اخترت لا، نحفظ بيانات هذا الهاتف في الحساب بدلها.',
              'Last saved: ${_when(remote.$2)}. Restore it? It will replace this phone\'s data. If you choose no, this phone\'s data replaces the account copy.',
            ),
            confirmText: tr('استرجع', 'Restore'),
          );
    if (restore) {
      final err = await c.restore();
      if (mounted) showSnack(context, err == null ? tr('استرجعنا بياناتك.', 'Your data is restored.') : _msg(err));
      if (widget.fromSetup && err == null && mounted) Navigator.pop(context);
    } else {
      await c.upload();
      if (mounted) showSnack(context, tr('حفظنا بيانات هذا الهاتف في حسابك.', 'This phone\'s data is saved to your account.'));
    }
  }

  String _when(DateTime d) => '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: GradientAppBarFrame(child: AppBar(title: Text(tr('حسابي', 'My account')))),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: c.signedIn ? _signedIn(t) : _form(t),
        ),
      ),
    );
  }

  List<Widget> _form(TextTheme t) => [
        Icon(Icons.cloud_sync_rounded, size: 56, color: Brand.green),
        const SizedBox(height: 10),
        Text(_signUp ? tr('أنشئ حسابك', 'Create your account') : tr('سجّل الدخول', 'Sign in'), textAlign: TextAlign.center, style: t.headlineSmall),
        const SizedBox(height: 6),
        Text(
          tr('بياناتك تُحفظ في حسابك تلقائيًا، فإن غيّرت هاتفك تسجّل الدخول وتجد كل شيء.', 'Your data saves to your account automatically, so a new phone gets everything back after you sign in.'),
          textAlign: TextAlign.center,
          style: t.bodyMedium?.copyWith(color: Brand.inkSoft),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          autofillHints: const [AutofillHints.email],
          decoration: InputDecoration(labelText: tr('الإيميل', 'Email'), prefixIcon: const Icon(Icons.alternate_email_rounded)),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _pass,
          obscureText: _hide,
          textDirection: TextDirection.ltr,
          autofillHints: [_signUp ? AutofillHints.newPassword : AutofillHints.password],
          decoration: InputDecoration(
            labelText: tr('كلمة المرور', 'Password'),
            prefixIcon: const Icon(Icons.lock_rounded),
            suffixIcon: IconButton(icon: Icon(_hide ? Icons.visibility_rounded : Icons.visibility_off_rounded), onPressed: () => setState(() => _hide = !_hide)),
          ),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : Text(_signUp ? tr('أنشئ الحساب', 'Create account') : tr('دخول', 'Sign in')),
        ),
        TextButton(
          onPressed: _busy ? null : () => setState(() => _signUp = !_signUp),
          child: Text(_signUp ? tr('عندي حساب: سجّل الدخول', 'I have an account: sign in') : tr('ليس عندي حساب: أنشئ واحدًا', 'No account? Create one')),
        ),
      ];

  List<Widget> _signedIn(TextTheme t) => [
        Card(
          child: ListTile(
            leading: Icon(Icons.verified_user_rounded, color: Brand.green, size: 32),
            title: Text(c.email ?? '', textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(c.syncing
                ? tr('جارٍ الحفظ…', 'Saving…')
                : c.lastSync == null
                    ? tr('بياناتك تُحفظ تلقائيًا بعد كل تغيير', 'Your data saves automatically after each change')
                    : tr('آخر حفظ: ${_when(c.lastSync!)}', 'Last saved: ${_when(c.lastSync!)}')),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: c.syncing
              ? null
              : () async {
                  final err = await c.upload();
                  if (mounted) showSnack(context, err == null ? tr('حُفظت بياناتك.', 'Saved.') : _msg(err));
                },
          icon: const Icon(Icons.cloud_upload_rounded),
          label: Text(tr('احفظ الآن', 'Save now')),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: c.syncing
              ? null
              : () async {
                  final ok = await confirmDialog(context,
                      title: tr('استرجاع من الحساب؟', 'Restore from account?'),
                      message: tr('ستحل نسخة الحساب محل بيانات هذا الهاتف.', 'The account copy will replace this phone\'s data.'),
                      confirmText: tr('استرجع', 'Restore'));
                  if (!ok) return;
                  final err = await c.restore();
                  if (mounted) {
                    showSnack(context, err == null ? tr('استرجعنا بياناتك.', 'Restored.') : (err == 'empty' ? tr('لا توجد نسخة في الحساب بعد.', 'No copy in the account yet.') : _msg(err)));
                  }
                },
          icon: const Icon(Icons.cloud_download_rounded),
          label: Text(tr('استرجع من الحساب', 'Restore from account')),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => c.signOut(),
          icon: const Icon(Icons.logout_rounded),
          label: Text(tr('تسجيل الخروج', 'Sign out')),
        ),
        const SizedBox(height: 24),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          onPressed: () async {
            final ok = await confirmDialog(
              context,
              title: tr('حذف حسابك؟', 'Delete your account?'),
              message: tr('نحذف الحساب ونسخة البيانات من الخادم نهائيًا. بيانات هذا الهاتف تبقى.', 'We permanently delete the account and its server copy. Data on this phone stays.'),
              destructive: true,
              confirmText: tr('احذف الحساب', 'Delete account'),
            );
            if (!ok) return;
            final err = await c.deleteAccount();
            if (mounted) showSnack(context, err == null ? tr('حُذف حسابك.', 'Your account is deleted.') : _msg(err));
          },
          icon: const Icon(Icons.delete_forever_rounded),
          label: Text(tr('حذف الحساب', 'Delete account')),
        ),
      ];
}
