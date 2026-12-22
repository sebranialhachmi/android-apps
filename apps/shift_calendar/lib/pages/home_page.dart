import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../shifts.dart';
import '../store.dart';
import 'setup_page.dart';

const _months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
const _weekdays = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
// أعمدة الشهر تبدأ بالسبت.
const _cols = ['سبت', 'أحد', 'إثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة'];

String dayName(DateTime d) => _weekdays[d.weekday - 1];

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store, this.now});
  final ShiftStore store;
  final DateTime? now;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late DateTime _today = dateOnly(widget.now ?? DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);

  Schedule get s => widget.store.schedule;

  @override
  void initState() {
    super.initState();
    if (widget.now == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.store.syncWidget();
        widget.store.syncReminders();
      });
    }
  }

  Future<void> _setup() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => SetupPage(store: widget.store)));
    if (mounted) setState(() => _today = dateOnly(widget.now ?? DateTime.now()));
  }

  Future<void> _editDay(DateTime day) async {
    final note = TextEditingController(text: s.notes[ymd(day)] ?? '');
    ShiftType? chosen = s.isOverridden(day) ? s.on(day) : null;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${dayName(day)} ${day.day} ${_months[day.month - 1]}', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('حسب النمط: ${s.patternOn(day).label}', style: TextStyle(color: Brand.inkSoft)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(label: const Text('حسب النمط'), selected: chosen == null, onSelected: (_) => set(() => chosen = null)),
                  for (final t in ShiftType.values)
                    ChoiceChip(
                      avatar: Icon(t.icon, size: 18, color: t.color),
                      label: Text(t == ShiftType.off ? 'راحة أو إجازة' : t.label),
                      selected: chosen == t,
                      onSelected: (_) => set(() => chosen = t),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(controller: note, decoration: const InputDecoration(labelText: 'ملاحظة (مثل: بدّلت مع زميل)')),
              const SizedBox(height: 14),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ')),
            ],
          ),
        ),
      ),
    );
    if (ok != true) return;
    s.setOverride(day, chosen);
    if (note.text.trim().isEmpty) {
      s.notes.remove(ymd(day));
    } else {
      s.notes[ymd(day)] = note.text.trim();
    }
    await widget.store.save();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final todayType = s.on(_today);
    final tomorrow = _today.add(const Duration(days: 1));
    final nextOff = s.nextOff(_today);
    final counts = s.monthCounts(_month);
    final first = DateTime(_month.year, _month.month);
    final lead = (first.weekday + 1) % 7; // السبت = 0
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final cells = <DateTime?>[for (var i = 0; i < lead; i++) null, for (var d = 1; d <= days; d++) DateTime(_month.year, _month.month, d)];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return AdScaffold(
      appBar: AppBar(
        title: Text(s.name.isEmpty ? appConfig.appName : s.name),
        actions: [
          IconButton(tooltip: 'نمط الدوام', icon: const Icon(Icons.tune_rounded), onPressed: _setup),
          SettingsButton(config: appConfig),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          HeroCard(
            color: todayType.color,
            child: Row(
              children: [
                Icon(todayType.icon, color: Colors.white, size: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('اليوم، ${dayName(_today)}', style: t.titleSmall?.copyWith(color: Colors.white70)),
                      Text(
                        todayType.isWork ? 'دوام ${todayType.label} ${s.timeOf(todayType)}' : 'يوم راحة',
                        style: t.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'غدًا: ${s.on(tomorrow).isWork ? 'دوام ${s.on(tomorrow).label}' : 'راحة'}'
                        '${todayType.isWork && nextOff != null ? ' · أقرب راحة ${nextOff.difference(_today).inDays == 1 ? 'غدًا' : '${dayName(nextOff)} ${nextOff.day}'}' : ''}',
                        style: t.bodyMedium?.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (s.notes[ymd(_today)] != null) ...[
            const SizedBox(height: 8),
            Card(child: ListTile(leading: const Icon(Icons.sticky_note_2_rounded), title: Text(s.notes[ymd(_today)]!))),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              IconButton(icon: const Icon(Icons.chevron_right_rounded), tooltip: 'الشهر السابق', onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1))),
              Expanded(child: Text('${_months[_month.month - 1]} ${_month.year}', textAlign: TextAlign.center, style: t.titleMedium)),
              IconButton(icon: const Icon(Icons.chevron_left_rounded), tooltip: 'الشهر التالي', onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1))),
            ],
          ),
          Row(children: [for (final c in _cols) Expanded(child: Text(c, textAlign: TextAlign.center, style: t.labelSmall))]),
          const SizedBox(height: 4),
          for (var r = 0; r < cells.length; r += 7)
            Row(
              children: [
                for (final d in cells.sublist(r, r + 7))
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: .8,
                      child: d == null ? const SizedBox() : _DayCell(day: d, type: s.on(d), today: d == _today, edited: s.isOverridden(d) || s.notes.containsKey(ymd(d)), onTap: () => _editDay(d)),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              for (final ty in ShiftType.values)
                if (counts[ty]! > 0 || s.pattern.contains(ty.letter))
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    CircleAvatar(radius: 6, backgroundColor: ty.color),
                    const SizedBox(width: 4),
                    Text('${ty.label}: ${counts[ty]}'),
                  ]),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'هذا الشهر ${counts.entries.where((e) => e.key.isWork).fold(0, (a, e) => a + e.value)} يوم دوام و${counts[ShiftType.off]} يوم راحة. اضغط أي يوم لتغييره أو كتابة ملاحظة.',
            textAlign: TextAlign.center,
            style: t.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.type, required this.today, required this.edited, required this.onTap});
  final DateTime day;
  final ShiftType type;
  final bool today;
  final bool edited;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(2),
    child: InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: type.color.withValues(alpha: type.isWork ? .85 : .18),
          borderRadius: BorderRadius.circular(10),
          border: today ? Border.all(color: Brand.ink, width: 2.5) : null,
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${day.day}', style: TextStyle(fontWeight: FontWeight.w800, color: type.isWork ? Colors.white : Brand.ink)),
                  Text(type.letter, style: TextStyle(fontSize: 11, color: type.isWork ? Colors.white : type.color)),
                ],
              ),
            ),
            if (edited) const PositionedDirectional(top: 3, end: 3, child: CircleAvatar(radius: 3, backgroundColor: Colors.white)),
          ],
        ),
      ),
    ),
  );
}
