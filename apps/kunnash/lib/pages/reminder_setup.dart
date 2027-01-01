import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../data/battery.dart';

/// خطوات تجعل التذكير يصل والتطبيق مغلق، مع حالة كل خطوة وزر يفتح الإعداد نفسه.
/// هواتف هونر وهواوي وشاومي وأوبو وفيفو تمنع التطبيق المغلق من إظهار التذكير حتى يُفتح،
/// إلا إذا سُمح له بالتشغيل التلقائي والتشغيل في الخلفية.
class ReminderSetupPage extends StatefulWidget {
  const ReminderSetupPage({super.key});

  @override
  State<ReminderSetupPage> createState() => _ReminderSetupPageState();
}

class _ReminderSetupPageState extends State<ReminderSetupPage> with WidgetsBindingObserver {
  bool? _notif, _exact, _battery;
  int _pending = 0;
  Map<String, Object?> _info = const {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // عند الرجوع من الإعدادات نعيد قراءة الحالة.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final r = Reminders.instance;
    final n = await r.enabled(), e = await r.canExact(), b = await Battery.unrestricted(), p = await r.pendingCount(), i = await Battery.info();
    if (mounted) {
      setState(() {
        _notif = n;
        _exact = e;
        _battery = b;
        _pending = p;
        _info = i;
      });
    }
  }

  String get _maker => '${_info['maker'] ?? ''} ${_info['brand'] ?? ''}'.toLowerCase();
  bool get _honor => _maker.contains('honor') || _maker.contains('huawei');
  bool get _xiaomi => _maker.contains('xiaomi') || _maker.contains('redmi') || _maker.contains('poco');
  bool get _oppo => _maker.contains('oppo') || _maker.contains('realme') || _maker.contains('oneplus');
  bool get _vivo => _maker.contains('vivo') || _maker.contains('iqoo');
  bool get _needsAutostart => _honor || _xiaomi || _oppo || _vivo;

  String get _autostartSteps {
    if (_honor) {
      return tr(
        'في الصفحة التي تفتح («تشغيل التطبيقات»): ابحث عن كنّاش، أطفئ المفتاح بجانبه، وفي النافذة التي تظهر فعّل الثلاثة: التشغيل التلقائي، والتشغيل الثانوي، والتشغيل في الخلفية، ثم «موافق».',
        'On the App launch page: find Kunnash, turn its switch off, then in the popup turn on all three: Auto-launch, Secondary launch, Run in background, then OK.',
      );
    }
    if (_xiaomi) return tr('فعّل «التشغيل التلقائي» بجانب كنّاش.', 'Turn on Autostart next to Kunnash.');
    if (_oppo) return tr('فعّل «التشغيل التلقائي» أو «السماح بالتشغيل» بجانب كنّاش.', 'Allow auto launch for Kunnash.');
    return tr('فعّل التشغيل في الخلفية لكنّاش.', 'Allow Kunnash to start in the background.');
  }

  @override
  Widget build(BuildContext context) {
    final soft = Theme.of(context).colorScheme.onSurfaceVariant;
    final sdk = _info['sdk'];
    return Scaffold(
      appBar: GradientAppBarFrame(child: AppBar(title: Text(tr('ليصلك التذكير والتطبيق مغلق', 'Reminders with the app closed')))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Text(
            _honor
                ? tr('هواتف هونر وهواوي توقف التطبيق المغلق فلا يظهر تذكيره حتى تفتحه. اتبع هذه الخطوات مرة واحدة:', 'Honor and Huawei phones stop closed apps, so reminders wait until you open them. Do these steps once:')
                : tr('اتبع هذه الخطوات مرة واحدة ليصلك التذكير في وقته:', 'Do these steps once so reminders come on time:'),
            style: TextStyle(color: soft),
          ),
          const SizedBox(height: 12),
          _Step(
            n: 1,
            ok: _notif,
            title: tr('السماح بالإشعارات', 'Allow notifications'),
            action: tr('السماح', 'Allow'),
            onTap: () async {
              await Reminders.instance.requestPermission();
              await Battery.openAppSettings();
            },
          ),
          _Step(
            n: 2,
            ok: _exact,
            title: tr('«المنبهات والتذكيرات»', '"Alarms & reminders"'),
            detail: tr('ليصل التذكير في دقيقته بالضبط.', 'So reminders come on the minute.'),
            action: tr('افتح', 'Open'),
            onTap: () => Reminders.instance.requestExactPermission(),
          ),
          if (_needsAutostart)
            _Step(
              n: 3,
              ok: null,
              title: _honor ? tr('«تشغيل التطبيقات»: إدارة يدوية', 'App launch: manage manually') : tr('التشغيل التلقائي', 'Autostart'),
              detail: _autostartSteps,
              action: tr('افتح الصفحة', 'Open page'),
              important: true,
              onTap: () => Battery.openAutostart(),
            ),
          _Step(
            n: _needsAutostart ? 4 : 3,
            ok: _battery,
            title: tr('البطارية: بلا قيود', 'Battery: unrestricted'),
            detail: _honor
                ? tr('في القائمة اختر «كل التطبيقات» ثم كنّاش ثم «عدم السماح» بالتحسين.', 'Choose All apps, then Kunnash, then Don\'t allow optimization.')
                : tr('اختر كنّاش ثم «غير مقيّد» أو «عدم التحسين».', 'Pick Kunnash, then Unrestricted / Don\'t optimize.'),
            action: tr('افتح', 'Open'),
            onTap: () => Battery.openBatterySettings(),
          ),
          if (_needsAutostart)
            _Step(
              n: 5,
              ok: null,
              title: tr('اقفل كنّاش في التطبيقات المفتوحة', 'Lock Kunnash in recent apps'),
              detail: tr('افتح قائمة التطبيقات المفتوحة، واسحب بطاقة كنّاش للأسفل حتى يظهر القفل. هكذا لا يُغلق عند «مسح الكل».',
                  'Open recent apps and pull the Kunnash card down until a lock shows, so Clear all does not close it.'),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: const Icon(Icons.timer_rounded),
            label: Text(tr('جرّب إشعارًا بعد دقيقة', 'Test a notification in 1 minute')),
            onPressed: () async {
              await Reminders.instance.requestPermission().catchError((_) => false);
              await Reminders.instance.schedule(
                id: Reminders.idFor('test-notification'),
                title: tr('وصل الإشعار', 'It works'),
                body: tr('تذكيرات كنّاش تصلك والتطبيق مغلق.', 'Kunnash reminders reach you with the app closed.'),
                at: DateTime.now().add(const Duration(minutes: 1)),
              );
              await _refresh();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(tr('اخرج من كنّاش الآن وأطفئ الشاشة، ويصلك إشعار خلال دقيقة.', 'Leave Kunnash and turn the screen off; a notification comes within a minute.')),
                ));
              }
            },
          ),
          const SizedBox(height: 16),
          Text(
            [
              '${_info['brand'] ?? ''} ${_info['model'] ?? ''}'.trim(),
              if (sdk != null) 'Android ${_info['release']} (API $sdk)',
              tr('تذكيرات مجدولة: $_pending', 'Scheduled reminders: $_pending'),
            ].where((x) => x.isNotEmpty).join(' · '),
            textAlign: TextAlign.center,
            style: TextStyle(color: soft, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.n, required this.ok, required this.title, this.detail, this.action, this.onTap, this.important = false});
  final int n;
  final bool? ok; // null = لا يمكن معرفته من التطبيق
  final String title;
  final String? detail;
  final String? action;
  final VoidCallback? onTap;
  final bool important;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = ok == true ? const Color(0xFF2F9E44) : (ok == false ? const Color(0xFFE8590C) : scheme.primary);
    return Card(
      shape: important ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: scheme.primary, width: 1.5)) : null,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutBack,
              child: CircleAvatar(
                key: ValueKey(ok),
                radius: 14,
                backgroundColor: color.withValues(alpha: .15),
                foregroundColor: color,
                child: ok == true
                    ? const Icon(Icons.check_rounded, size: 18)
                    : (ok == false ? const Icon(Icons.priority_high_rounded, size: 18) : Text('$n', style: const TextStyle(fontWeight: FontWeight.w800))),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  if (ok != null)
                    Text(ok! ? tr('مفعّل', 'On') : tr('غير مفعّل', 'Off'), style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700)),
                  if (detail != null) ...[
                    const SizedBox(height: 4),
                    Text(detail!, style: TextStyle(color: scheme.onSurfaceVariant)),
                  ],
                  if (action != null && onTap != null && ok != true) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: important ? FilledButton(onPressed: onTap, child: Text(action!)) : OutlinedButton(onPressed: onTap, child: Text(action!)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
