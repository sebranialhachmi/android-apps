import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../config.dart';
import '../hijri.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store, this.today});
  final LocalStore store;
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final now = dateOnly(today ?? DateTime.now());
    return DefaultTabController(
      length: 3,
      child: AdScaffold(
        appBar: AppBar(
          title: Text(appConfig.appName),
          actions: [SettingsButton(config: appConfig)],
          bottom: const TabBar(tabs: [
            Tab(text: 'اليوم', icon: Icon(Icons.today_rounded)),
            Tab(text: 'تحويل', icon: Icon(Icons.swap_horiz_rounded)),
            Tab(text: 'العمر', icon: Icon(Icons.cake_rounded)),
          ]),
        ),
        body: TabBarView(children: [
          TodayTab(today: now),
          ConvertTab(today: now),
          AgeTab(store: store, today: now),
        ]),
      ),
    );
  }
}

class TodayTab extends StatelessWidget {
  const TodayTab({super.key, required this.today});
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final h = toHijri(today);
    final occ = upcoming(today);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      HeroCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(dayName(today), style: t.titleMedium?.copyWith(color: Colors.white70)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text('${h.day} ${hijriMonths[h.month - 1]}',
                style: t.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          Text('${h.year} هـ', style: t.titleLarge?.copyWith(color: Colors.white)),
          const SizedBox(height: 8),
          Text('${gregText(today)} م', style: t.bodyLarge?.copyWith(color: Colors.white70)),
        ]),
      ),
      const SizedBox(height: 20),
      const SectionTitle('المناسبات القادمة'),
      const SizedBox(height: 8),
      for (final o in occ)
        Card(
          child: ListTile(
            leading: IconBadge(_iconFor(o.name), size: 42),
            title: Text(o.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${o.hijri} · ${gregText(o.date)}'),
            trailing: _Days(daysBetween(today, o.date)),
          ),
        ),
      const SizedBox(height: 8),
      Text('بتقويم أم القرى، وقد يختلف يومًا حسب رؤية الهلال.',
          style: t.bodySmall, textAlign: TextAlign.center),
    ]);
  }

  static IconData _iconFor(String n) => switch (n) {
        'بداية رمضان' => Icons.nightlight_round,
        'عيد الفطر' || 'عيد الأضحى' => Icons.celebration_rounded,
        'يوم عرفة' => Icons.landscape_rounded,
        _ => Icons.event_rounded,
      };
}

class _Days extends StatelessWidget {
  const _Days(this.days);
  final int days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
      child: Text(days == 0 ? 'اليوم' : 'بعد $days يوم',
          style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700)),
    );
  }
}

class ConvertTab extends StatefulWidget {
  const ConvertTab({super.key, required this.today});
  final DateTime today;

  @override
  State<ConvertTab> createState() => _ConvertTabState();
}

class _ConvertTabState extends State<ConvertTab> with AutomaticKeepAliveClientMixin {
  late DateTime _greg = widget.today;
  late HDate _h = toHijri(widget.today);

  @override
  bool get wantKeepAlive => true;

  Future<void> _pickGreg() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _greg,
      firstDate: toGregorian(const HDate(minHijriYear, 1, 1)),
      lastDate: toGregorian(const HDate(maxHijriYear, 12, 1)),
    );
    if (d != null) setState(() => _greg = dateOnly(d));
  }

  void _setH({int? y, int? m, int? d}) {
    final ny = y ?? _h.year, nm = m ?? _h.month;
    final max = hijriMonthDays(ny, nm);
    final nd = (d ?? _h.day).clamp(1, max);
    setState(() => _h = HDate(ny, nm, nd));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final t = Theme.of(context).textTheme;
    final gh = toHijri(_greg);
    final hg = toGregorian(_h);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      const SectionTitle('من ميلادي إلى هجري'),
      const SizedBox(height: 8),
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            OutlinedButton.icon(
              onPressed: _pickGreg,
              icon: const Icon(Icons.edit_calendar_rounded),
              label: Text('${gregText(_greg)} م'),
            ),
            const SizedBox(height: 12),
            Text('$gh', textAlign: TextAlign.center, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            Text(dayName(_greg), textAlign: TextAlign.center, style: t.bodyMedium),
          ]),
        ),
      ),
      const SizedBox(height: 20),
      const SectionTitle('من هجري إلى ميلادي'),
      const SizedBox(height: 8),
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<int>(
                  initialValue: _h.day,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'اليوم'),
                  items: [
                    for (var i = 1; i <= hijriMonthDays(_h.year, _h.month); i++)
                      DropdownMenuItem(value: i, child: Text('$i')),
                  ],
                  onChanged: (v) => _setH(d: v),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: DropdownButtonFormField<int>(
                  initialValue: _h.month,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'الشهر'),
                  items: [
                    for (var i = 1; i <= 12; i++)
                      DropdownMenuItem(value: i, child: Text(hijriMonths[i - 1], overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (v) => _setH(m: v),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<int>(
                  initialValue: _h.year,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'السنة'),
                  items: [
                    for (var y = minHijriYear; y < maxHijriYear; y++)
                      DropdownMenuItem(value: y, child: Text('$y')),
                  ],
                  onChanged: (v) => _setH(y: v),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Text('${gregText(hg)} م', textAlign: TextAlign.center, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            Text(dayName(hg), textAlign: TextAlign.center, style: t.bodyMedium),
          ]),
        ),
      ),
    ]);
  }
}

class AgeTab extends StatefulWidget {
  const AgeTab({super.key, required this.store, required this.today});
  final LocalStore store;
  final DateTime today;

  @override
  State<AgeTab> createState() => _AgeTabState();
}

class _AgeTabState extends State<AgeTab> with AutomaticKeepAliveClientMixin {
  late DateTime? _birth = _load();

  DateTime? _load() {
    final v = widget.store.getString('birth');
    return v == null ? null : DateTime.tryParse(v);
  }

  @override
  bool get wantKeepAlive => true;

  Future<void> _pick() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _birth ?? DateTime(widget.today.year - 25, 1, 1),
      firstDate: toGregorian(const HDate(minHijriYear, 1, 1)),
      lastDate: widget.today,
      helpText: 'تاريخ ميلادك',
    );
    if (d == null) return;
    setState(() => _birth = dateOnly(d));
    widget.store.setString('birth', _birth!.toIso8601String());
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final t = Theme.of(context).textTheme;
    final b = _birth;
    if (b == null) {
      return ListView(padding: const EdgeInsets.all(16), children: [
        const EmptyState(
          icon: Icons.cake_rounded,
          title: 'اختر تاريخ ميلادك',
          subtitle: 'ونحسب لك عمرك بالهجري والميلادي.',
        ),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _pick, icon: const Icon(Icons.edit_calendar_rounded), label: const Text('تاريخ الميلاد')),
      ]);
    }
    final today = widget.today;
    final (gy, gm, gd) = gregAge(b, today);
    final (hy, hm, hd) = hijriAge(b, today);
    final next = nextBirthday(b, today);
    final toNext = daysBetween(today, next);
    final lived = daysBetween(b, today);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      HeroCard(
        onTap: _pick,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('عمرك', style: t.titleSmall?.copyWith(color: Colors.white70)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text('$gy سنة', style: t.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          Text('و$gm شهر و$gd يوم', style: t.titleMedium?.copyWith(color: Colors.white)),
          const SizedBox(height: 8),
          Text('مولود ${gregText(b)} م · ${toHijri(b)}', style: t.bodyMedium?.copyWith(color: Colors.white70)),
        ]),
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: StatTile(icon: Icons.nightlight_round, label: 'بالهجري', value: '$hy سنة')),
        const SizedBox(width: 10),
        Expanded(
          child: StatTile(
            icon: Icons.cake_rounded,
            label: 'عيد ميلادك',
            value: toNext == 0 ? 'اليوم 🎉' : 'بعد $toNext يوم',
          ),
        ),
      ]),
      const SizedBox(height: 12),
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            InfoRow('العمر الهجري', '$hy سنة و$hm شهر و$hd يوم'),
            InfoRow('عشت', '${Fmt.integer(lived)} يوم'),
            InfoRow('بالأسابيع', '${Fmt.integer(lived ~/ 7)} أسبوع'),
            InfoRow('يوم ولادتك', dayName(b)),
            InfoRow('عيد ميلادك القادم', '${gregText(next)} (${dayName(next)})'),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
          child: OutlinedButton.icon(onPressed: _pick, icon: const Icon(Icons.edit_calendar_rounded), label: const Text('تغيير التاريخ')),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.share_rounded),
            label: const Text('مشاركة'),
            onPressed: () => SharePlus.instance.share(ShareParams(
              text: 'عمري $gy سنة و$gm شهر و$gd يوم (بالهجري $hy سنة)، وعشت ${Fmt.integer(lived)} يوم.\n'
                  'محسوب بتطبيق ${appConfig.appName}',
            )),
          ),
        ),
      ]),
    ]);
  }
}
