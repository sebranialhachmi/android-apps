import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../data/cloud.dart';
import 'account_page.dart';

import '../config.dart';
import '../data/app_data.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import 'ui.dart';

/// أول تشغيل: اللغة ثم العملة ثم الملف الشخصي والرصيد والراتب.
class SetupPage extends StatefulWidget {
  const SetupPage({super.key, required this.data, required this.onDone});
  final AppData data;
  final VoidCallback onDone;

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  final _page = PageController();
  int _step = 0;
  final _name = TextEditingController();
  final _balance = TextEditingController();
  final _income = TextEditingController();
  int _payday = 27;
  bool _auto = true;

  AppData get d => widget.data;

  void _go(int s) {
    setState(() => _step = s);
    _page.animateToPage(s, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
  }

  Future<void> _finish() async {
    final p = d.profile;
    p.name = _name.text.trim();
    p.income = Fmt.parse(_income.text) ?? 0;
    p.payday = _payday;
    p.autoSalary = _auto && p.income > 0;
    final opening = Fmt.parse(_balance.text) ?? 0;
    final now = DateTime.now();
    if (opening != 0) {
      d.txns.add(
        Txn(
          type: opening > 0 ? TxnType.income : TxnType.expense,
          amount: opening.abs(),
          categoryId: opening > 0 ? 'income_other' : 'other',
          note: tr('الرصيد الافتتاحي', 'Opening balance'),
          date: now,
        ),
      );
    }
    if (p.autoSalary) {
      // الراتب يُضاف من الشهر القادم، لأن الرصيد الحالي يشمل راتب هذا الشهر.
      p.lastSalary = monthKey(DateTime(now.year, now.month - (now.day >= _payday ? 0 : 1)));
    }
    d.isSetUp = true;
    await d.save();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: BrandBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Row(
                  children: [
                    Image.asset('assets/logo.png', width: 48, height: 48),
                    const SizedBox(width: 12),
                    Expanded(child: Text(appConfig.name, style: t.headlineSmall)),
                    for (var i = 0; i < 3; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _step ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(color: i <= _step ? Brand.green : Brand.line, borderRadius: BorderRadius.circular(8)),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _page,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [_language(t), _currency(t), _profile(t)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _title(TextTheme t, String title, String sub) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 12, 4, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: t.headlineSmall),
        const SizedBox(height: 6),
        Text(sub, style: t.bodyMedium?.copyWith(color: Brand.inkSoft)),
      ],
    ),
  );

  Widget _language(TextTheme t) {
    Widget option(String code, String label, String sub) {
      final selected = d.profile.language == code;
      return Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: selected ? Brand.green : Brand.line, width: selected ? 2 : 1),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          leading: CircleAvatar(
            backgroundColor: selected ? Brand.green : Brand.mint,
            foregroundColor: selected ? Colors.white : Brand.onMint,
            child: Text(code.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          title: Text(label, style: t.titleLarge),
          subtitle: Text(sub),
          trailing: selected ? Icon(Icons.check_circle_rounded, color: Brand.green) : null,
          onTap: () async {
            await d.setLanguage(code);
            setState(() {});
          },
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (Cloud.instance.enabled)
          ListenableBuilder(
            listenable: Cloud.instance,
            builder: (context, _) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Cloud.instance.signedIn
                    ? Row(
                        children: [
                          Icon(Icons.cloud_done_rounded, color: Brand.green),
                          const SizedBox(width: 10),
                          Expanded(child: Text(tr('حسابك جاهز: ${Cloud.instance.email}', 'Your account is ready: ${Cloud.instance.email}'))),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.cloud_sync_rounded, color: Brand.green, size: 30),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  tr('احفظ بياناتك في حساب بالإيميل، فلا تضيع إن غيّرت هاتفك.', 'Save your data to an email account so it is safe if you change phones.'),
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton(
                                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AccountPage(data: d, startSignUp: true, popWhenDone: true))),
                                  child: Text(tr('أنشئ حسابًا', 'Create account')),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () async {
                                    await Navigator.push(context, MaterialPageRoute(builder: (_) => AccountPage(data: d, fromSetup: true)));
                                    if (d.isSetUp) widget.onDone();
                                  },
                                  child: Text(tr('عندي حساب', 'I have one')),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
          ),
        _title(
          t,
          tr('اختر اللغة', 'Choose your language'),
          tr('تقدر تغيّرها لاحقًا من الملف الشخصي.', 'You can change it later in your profile.'),
        ),
        option('ar', 'العربية', 'Arabic'),
        const SizedBox(height: 10),
        option('en', 'English', 'الإنجليزية'),
        const SizedBox(height: 24),
        FilledButton(onPressed: () => _go(1), child: Text(tr('التالي', 'Next'))),
      ],
    );
  }

  Widget _currency(TextTheme t) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _title(
            t,
            tr('اختر العملة', 'Choose your currency'),
            tr('كل المبالغ في التطبيق تظهر بها.', 'All amounts in the app use it.'),
          ),
        ),
        Expanded(
          child: GridView.count(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.2,
            children: [
              for (final c in currencies)
                _CurrencyTile(
                  currency: c,
                  selected: d.profile.currency == c.code,
                  onTap: () async {
                    await d.setCurrency(c.code);
                    setState(() {});
                  },
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(onPressed: () => _go(0), child: Text(tr('رجوع', 'Back'))),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(onPressed: () => _go(2), child: Text(tr('التالي', 'Next'))),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _profile(TextTheme t) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _title(
          t,
          tr('ملفك الشخصي', 'Your profile'),
          tr('كلها اختيارية، وتقدر تعدّلها في أي وقت.', 'All optional. You can edit them any time.'),
        ),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: tr('اسمك', 'Your name'), prefixIcon: const Icon(Icons.person_rounded)),
        ),
        const SizedBox(height: 12),
        AmountField(controller: _balance, label: tr('كم معك الآن؟ (رصيدك الحالي)', 'How much do you have now?')),
        const SizedBox(height: 12),
        AmountField(controller: _income, label: tr('راتبك أو دخلك الشهري', 'Your monthly salary or income')),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.event_rounded),
                title: Text(tr('يوم نزول الراتب', 'Payday')),
                trailing: DropdownButton<int>(
                  value: _payday,
                  underline: const SizedBox(),
                  items: [for (var i = 1; i <= 28; i++) DropdownMenuItem(value: i, child: Text('$i'))],
                  onChanged: (v) => setState(() => _payday = v ?? _payday),
                ),
              ),
              SwitchListTile(
                value: _auto,
                onChanged: (v) => setState(() => _auto = v),
                secondary: const Icon(Icons.autorenew_rounded),
                title: Text(tr('أضف راتبي تلقائيًا كل شهر', 'Add my salary automatically each month')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(onPressed: () => _go(1), child: Text(tr('رجوع', 'Back'))),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FilledButton(onPressed: _finish, child: Text(tr('ابدأ', 'Start'))),
            ),
          ],
        ),
      ],
    );
  }
}

class _CurrencyTile extends StatelessWidget {
  const _CurrencyTile({required this.currency, required this.selected, required this.onTap});
  final Currency currency;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Brand.mint : Brand.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? Brand.green : Brand.line, width: selected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Text(
                currency.symbol,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Brand.green),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  currency.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
