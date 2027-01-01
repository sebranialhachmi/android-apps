import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../config.dart';
import '../data/app_data.dart';
import '../data/catalog.dart';
import '../data/cloud.dart';
import 'account_page.dart';
import 'extras_pages.dart';
import 'split_pages.dart';
import 'tasks_tab.dart' show showReminderHelp;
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
                leading: ProfileAvatar(name: d.profile.name, photo: d.profile.photo),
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
              icon: Icons.notifications_active_rounded,
              color: const Color(0xFFE8590C),
              title: tr('الإشعارات والتذكيرات', 'Notifications & reminders'),
              subtitle: tr('التقرير الشهري، الديون، الاشتراكات، وتجربة إشعار', 'Monthly report, debts, subscriptions, test a notification'),
              onTap: () => open(NotificationsPage(data: d)),
            ),
            _Tile(
              icon: Icons.account_balance_wallet_rounded,
              color: const Color(0xFF4263EB),
              title: tr('المحفظة', 'Wallet'),
              subtitle: tr('حساباتك وبطاقاتك بأي عملة', 'Your accounts and cards in any currency'),
              onTap: () => open(WalletPage(data: d)),
            ),
            _Tile(
              icon: Icons.shopping_cart_rounded,
              color: const Color(0xFFF76707),
              title: tr('قائمة المشتريات', 'Shopping list'),
              subtitle: tr('اكتب ما تحتاجه وسجّله كمصروف بعد الشراء', 'List what you need and record it as spending'),
              onTap: () => open(ShoppingPage(data: d)),
            ),
            _Tile(
              icon: Icons.sticky_note_2_rounded,
              color: const Color(0xFFF59F00),
              title: tr('مفكرتي', 'My notes'),
              subtitle: tr('ملاحظاتك في مكان واحد', 'Your notes in one place'),
              onTap: () => open(NotesPage(data: d)),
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

  /// يختار صورة من المعرض وينسخها داخل التطبيق.
  Future<void> _pickPhoto() async {
    try {
      final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512, imageQuality: 85);
      if (x == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final dest = '${dir.path}/profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(x.path).copy(dest);
      final old = d.profile.photo;
      d.profile.photo = dest;
      await d.save();
      if (old != null && old != dest) {
        try {
          await File(old).delete();
        } catch (_) {}
      }
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) showSnack(context, tr('تعذّر فتح الصور', 'Could not open your photos'));
    }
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
          Center(
            child: Stack(
              children: [
                GestureDetector(onTap: _pickPhoto, child: ProfileAvatar(name: _name.text, photo: p.photo, radius: 48)),
                PositionedDirectional(
                  bottom: 0,
                  end: 0,
                  child: Material(
                    color: Brand.green,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: tr('صورتك الشخصية', 'Your photo'),
                      icon: const Icon(Icons.photo_camera_rounded, color: Colors.white, size: 18),
                      onPressed: _pickPhoto,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (p.photo != null)
            Center(
              child: TextButton(
                onPressed: () async {
                  final old = p.photo;
                  p.photo = null;
                  await d.save();
                  if (old != null) {
                    try {
                      await File(old).delete();
                    } catch (_) {}
                  }
                  if (mounted) setState(() {});
                },
                child: Text(tr('إزالة الصورة', 'Remove photo')),
              ),
            ),
          const SizedBox(height: 12),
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
                CoreSwitchTile(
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
          SectionTitle(tr('المظهر', 'Appearance')),
          const SizedBox(height: 8),
          const ThemePicker(),
          const SizedBox(height: 16),
          SectionTitle(tr('اللغة', 'Language')),
          const SizedBox(height: 8),
          GlideSegmentedButton<String>(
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


/// إعدادات الإشعارات: ما يصل للمستخدم، وما يجعل التذكير يصل والتطبيق مغلق.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key, required this.data});
  final AppData data;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        final d = data;
        final upcoming = d.moneyReminders(DateTime.now()).take(4).toList();
        final soft = Theme.of(context).colorScheme.onSurfaceVariant;
        return Scaffold(
          appBar: GradientAppBarFrame(child: AppBar(title: Text(tr('الإشعارات والتذكيرات', 'Notifications & reminders')))),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.notifications_active_rounded),
                  title: Text(tr('ليصلك التذكير والتطبيق مغلق', 'Reminders with the app closed'), style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(tr('خطوات بأزرار تفتح إعدادات هاتفك مباشرة', 'Steps with buttons that open your phone settings')),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => showReminderHelp(context),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(children: [
                  CoreSwitchTile(
                    value: d.notifMonthly,
                    onChanged: (v) => d.setNotif('notif_monthly', v),
                    title: Text(tr('التقرير الشهري', 'Monthly report')),
                    subtitle: Text(tr('أول كل شهر: كم صرفت وكم دخل وكم بقي لك، ويوم 20: كم صرفت حتى الآن.', 'On the 1st: spent, earned and left. On the 20th: spent so far.')),
                  ),
                  CoreSwitchTile(
                    value: d.notifDebts,
                    onChanged: (v) => d.setNotif('notif_debts', v),
                    title: Text(tr('ملخص الديون', 'Debts summary')),
                    subtitle: Text(tr('يوم 15 من كل شهر: كم لك وكم عليك، ومع من.', 'On the 15th: what you are owed and what you owe, and with whom.')),
                  ),
                  CoreSwitchTile(
                    value: d.notifSubs,
                    onChanged: (v) => d.setNotif('notif_subs', v),
                    title: Text(tr('تجديد الاشتراكات', 'Subscription renewals')),
                    subtitle: Text(tr('قبل كل تجديد بالأيام التي اخترتها للاشتراك.', 'Before each renewal, by the days you chose.')),
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                child: Text(
                  tr('تذكيرات دفعات الديون والأقساط والمهام تُضبط من صفحة كل واحدة منها.', 'Debt instalments, instalment goals and tasks are set on their own pages.'),
                  style: TextStyle(color: soft),
                ),
              ),
              if (upcoming.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
                  child: Text(tr('القادم', 'Coming up'), style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
                for (final r in upcoming)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.notifications_rounded),
                      title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${Fmt.date(r.at)} · ${r.at.hour.toString().padLeft(2, '0')}:${r.at.minute.toString().padLeft(2, '0')}'),
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.timer_rounded),
                label: Text(tr('جرّب إشعارًا بعد دقيقة', 'Test a notification in 1 minute')),
                onPressed: () async {
                  await Reminders.instance.requestPermission().catchError((_) => false);
                  final at = DateTime.now().add(const Duration(minutes: 1));
                  await Reminders.instance.schedule(
                    id: Reminders.idFor('test-notification'),
                    title: tr('وصل الإشعار', 'It works'),
                    body: tr('تذكيرات كنّاش تصلك والتطبيق مغلق.', 'Kunnash reminders reach you with the app closed.'),
                    at: at,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(tr('أغلق كنّاش الآن وأطفئ الشاشة، ويصلك إشعار خلال دقيقة.', 'Close Kunnash and turn the screen off; a notification comes within a minute.')),
                    ));
                  }
                },
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Icons.battery_alert_rounded),
                label: Text(tr('التذكير لا يصل والتطبيق مغلق؟', 'Reminders not coming when closed?')),
                onPressed: () => showReminderHelp(context),
              ),
            ],
          ),
        );
      },
    );
  }
}
