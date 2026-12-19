import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../config.dart';
import '../data/app_data.dart';
import '../data/catalog.dart';
import '../data/cloud.dart';
import 'account_page.dart';
import 'split_pages.dart';
import 'ui.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key, required this.data});
  final AppData data;

  @override
  Widget build(BuildContext context) {
    final d = data;
    void open(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    return Scaffold(
      appBar: GradientAppBarFrame(child: AppBar(title: Text(tr('حسابي والمزيد', 'Account & more')))),
      body: ListenableBuilder(
        listenable: d,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Card(
              child: ListTile(
                onTap: () => open(ProfilePage(data: d)),
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: Brand.mint,
                  foregroundColor: Brand.greenDeep,
                  child: Text(
                    d.profile.name.isEmpty ? '?' : d.profile.name.characters.first,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ),
                title: Text(
                  d.profile.name.isEmpty ? tr('ملفك الشخصي', 'Your profile') : d.profile.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text('${currencyOf(d.profile.currency).name} · ${d.profile.language == 'en' ? 'English' : 'العربية'}'),
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            ),
            const SizedBox(height: 12),
            if (Cloud.instance.enabled)
              ListenableBuilder(
                listenable: Cloud.instance,
                builder: (context, _) => _Tile(
                  icon: Cloud.instance.signedIn ? Icons.cloud_done_rounded : Icons.cloud_upload_rounded,
                  color: const Color(0xFF1C7ED6),
                  title: Cloud.instance.signedIn ? tr('حسابي', 'My account') : tr('احفظ بياناتك في حساب', 'Save your data to an account'),
                  subtitle: Cloud.instance.signedIn
                      ? (Cloud.instance.email ?? '')
                      : tr('سجّل بالإيميل لتبقى بياناتك إن غيّرت هاتفك', 'Sign up by email to keep your data if you change phones'),
                  onTap: () => open(AccountPage(data: d)),
                ),
              ),
            _Tile(
              icon: Icons.groups_rounded,
              color: const Color(0xFFF76707),
              title: tr('تقسيم الفاتورة', 'Split the bill'),
              subtitle: tr('طلعات ورحلات مع الأصحاب', 'Outings and trips with friends'),
              onTap: () => open(SplitPage(data: d)),
            ),
            _Tile(
              icon: Icons.backup_rounded,
              color: const Color(0xFF868E96),
              title: tr('نسخة احتياطية', 'Backup'),
              subtitle: tr('أرسل بياناتك لنفسك كملف', 'Send your data to yourself as a file'),
              onTap: () => SharePlus.instance.share(ShareParams(text: d.exportJson(), subject: 'kunnash-backup.json')),
            ),
            _Tile(
              icon: Icons.delete_forever_rounded,
              color: const Color(0xFFE03131),
              title: tr('مسح كل البيانات', 'Erase all data'),
              subtitle: tr(
                'يمسح المصاريف والصناديق والديون والاشتراكات من هذا الهاتف',
                'Erases spending, pots, debts and subscriptions from this phone',
              ),
              onTap: () async {
                final ok = await confirmDialog(
                  context,
                  title: tr('مسح كل بياناتك؟', 'Erase all your data?'),
                  message: tr(
                    'لا يمكن التراجع عن هذا. خذ نسخة احتياطية أولًا إن أردت.',
                    'This cannot be undone. Make a backup first if you want one.',
                  ),
                  destructive: true,
                  confirmText: tr('امسح الكل', 'Erase all'),
                );
                if (!ok) return;
                await d.wipe();
                if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
              },
            ),
            _Tile(
              icon: Icons.settings_rounded,
              color: Brand.green,
              title: tr('إعدادات التطبيق', 'App settings'),
              subtitle: tr('الخصوصية، التقييم، المشاركة', 'Privacy, rating, sharing'),
              onTap: () => open(AboutSettingsPage(config: appConfig)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.color, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Card(
      child: ListTile(
        onTap: onTap,
        leading: ColorBadge(icon: icon, color: color),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    ),
  );
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.data});
  final AppData data;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  AppData get d => widget.data;
  late final _name = TextEditingController(text: d.profile.name);
  late final _income = TextEditingController(text: d.profile.income > 0 ? Fmt.number(d.profile.income) : '');

  Future<void> _save() async {
    d.profile
      ..name = _name.text.trim()
      ..income = Fmt.parse(_income.text) ?? 0;
    if (d.profile.income <= 0) d.profile.autoSalary = false;
    await d.save();
  }

  @override
  void dispose() {
    _save();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = d.profile;
    return Scaffold(
      appBar: GradientAppBarFrame(child: AppBar(title: Text(tr('الملف الشخصي', 'Profile')))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: tr('اسمك', 'Your name'), prefixIcon: const Icon(Icons.person_rounded)),
          ),
          const SizedBox(height: 12),
          AmountField(controller: _income, label: tr('راتبك أو دخلك الشهري', 'Monthly salary or income')),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.event_rounded),
                  title: Text(tr('يوم نزول الراتب', 'Payday')),
                  trailing: DropdownButton<int>(
                    value: p.payday,
                    underline: const SizedBox(),
                    items: [for (var i = 1; i <= 28; i++) DropdownMenuItem(value: i, child: Text('$i'))],
                    onChanged: (v) => setState(() => p.payday = v ?? p.payday),
                  ),
                ),
                SwitchListTile(
                  value: p.autoSalary,
                  onChanged: (v) async {
                    await _save();
                    setState(() {
                      p.autoSalary = v && p.income > 0;
                      if (p.autoSalary && p.lastSalary == null) {
                        final now = DateTime.now();
                        p.lastSalary = '${now.year}-${now.month.toString().padLeft(2, '0')}';
                      }
                    });
                    if (v && p.income <= 0 && context.mounted) showSnack(context, tr('اكتب راتبك أولًا', 'Enter your salary first'));
                  },
                  secondary: const Icon(Icons.autorenew_rounded),
                  title: Text(tr('أضف راتبي تلقائيًا كل شهر', 'Add my salary automatically each month')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionTitle(tr('اللغة', 'Language')),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'ar', label: Text('العربية')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {p.language},
            onSelectionChanged: (s) async {
              await _save();
              await d.setLanguage(s.first);
              if (mounted) setState(() {});
            },
          ),
          const SizedBox(height: 16),
          SectionTitle(tr('العملة', 'Currency')),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: p.currency,
            isExpanded: true,
            items: [for (final c in currencies) DropdownMenuItem(value: c.code, child: Text('${c.symbol}  ${c.name}'))],
            onChanged: (v) async {
              if (v == null) return;
              await d.setCurrency(v);
              if (mounted) setState(() {});
            },
          ),
          const SizedBox(height: 8),
          Text(
            tr('تغيير العملة يغيّر الرمز فقط ولا يحوّل المبالغ.', 'Changing currency changes the symbol only. Amounts are not converted.'),
            style: TextStyle(color: Brand.inkSoft, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
