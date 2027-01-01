import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_data.dart';
import '../data/battery.dart';
import '../data/tasks.dart';
import 'ui.dart';

const tasksColor = Color(0xFF3B5BDB);

/// قسم «مهامي»: مهام اليوم، وشريط أيام الأسبوع، وتصفية بالفئة.
class TasksTab extends StatefulWidget {
  const TasksTab({super.key, required this.data, this.now});
  final AppData data;

  /// للاختبارات.
  final DateTime? now;

  @override
  State<TasksTab> createState() => TasksTabState();
}

class TasksTabState extends State<TasksTab> {
  late DateTime _day = TaskItem.dateOnly(widget.now ?? DateTime.now());
  String? _cat;

  DateTime get day => _day;
  DateTime get _today => TaskItem.dateOnly(widget.now ?? DateTime.now());

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final t = Theme.of(context).textTheme;
    final summary = DayTasks(_day, d.tasks);
    final shown = summary.items.where((x) => _cat == null || x.category == _cat).toList();
    final isToday = _day == _today;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
      children: [
        HeroCard(
          color: tasksColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isToday ? tr('مهام اليوم', 'Today\'s tasks') : _dayTitle(_day), style: t.titleSmall?.copyWith(color: Colors.white70)),
              const SizedBox(height: 2),
              Text(
                summary.total == 0
                    ? tr('لا مهام بعد', 'No tasks yet')
                    : tr('أنجزت ${summary.done} من ${summary.total}', '${summary.done} of ${summary.total} done'),
                style: t.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              _ProgressBar(value: summary.total == 0 ? 0 : summary.done / summary.total),
              if (summary.missed > 0 || summary.pending > 0) ...[
                const SizedBox(height: 8),
                Text(
                  [
                    if (summary.pending > 0) tr('${summary.pending} باقية', '${summary.pending} left'),
                    if (summary.missed > 0) tr('${summary.missed} لم تُنجز', '${summary.missed} not done'),
                  ].join(' · '),
                  style: t.bodyMedium?.copyWith(color: Colors.white70),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        _WeekStrip(
          selected: _day,
          today: _today,
          tasks: d.tasks,
          onPick: (x) => setState(() => _day = x),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _CatChip(label: tr('الكل', 'All'), color: tasksColor, selected: _cat == null, onTap: () => setState(() => _cat = null)),
              for (final c in TaskCat.all)
                _CatChip(label: c.label, color: c.color, icon: c.icon, selected: _cat == c.key, onTap: () => setState(() => _cat = _cat == c.key ? null : c.key)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: EmptyState(
              icon: Icons.checklist_rounded,
              title: summary.total == 0 ? tr('لا مهام في هذا اليوم', 'No tasks on this day') : tr('لا مهام في هذه الفئة', 'No tasks in this category'),
              subtitle: tr('اضغط + لتكتب مهمة، ويمكنك جعلها تتكرر مع تذكير.', 'Tap + to write a task. You can make it repeat with a reminder.'),
            ),
          )
        else
          for (final task in shown)
            Padding(
              key: ValueKey('task-${task.id}'),
              padding: const EdgeInsets.only(bottom: 8),
              child: _TaskTile(data: d, task: task, day: _day),
            ),
        if (d.tasks.any((x) => x.remind))
          Center(
            child: TextButton.icon(
              onPressed: () => showReminderHelp(context),
              icon: const Icon(Icons.notifications_off_outlined, size: 18),
              label: Text(tr('التذكير لا يصل والتطبيق مغلق؟', 'Reminders not coming when the app is closed?')),
            ),
          ),
      ],
    );
  }
}

String _dayTitle(DateTime d) => '${_weekdayName(d)} ${d.day}/${d.month}';

String _weekdayName(DateTime d, {bool short = false}) {
  const ar = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  const arShort = ['إثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت', 'أحد'];
  const en = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  const enShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final i = d.weekday - 1;
  return tr(short ? arShort[i] : ar[i], short ? enShort[i] : en[i]);
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: reduceMotion(context) ? Duration.zero : const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: v, minHeight: 8, color: Colors.white, backgroundColor: Colors.white24),
        ),
      );
}

/// شريط أيام الأسبوع: خلفية اليوم المختار تنزلق من اليوم السابق إلى الجديد بنابض.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.selected, required this.today, required this.tasks, required this.onPick});
  final DateTime selected, today;
  final List<TaskItem> tasks;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    // الأسبوع يبدأ يوم السبت.
    final offset = (selected.weekday + 1) % 7;
    final first = DateTime(selected.year, selected.month, selected.day - offset);
    final days = [for (var i = 0; i < 7; i++) DateTime(first.year, first.month, first.day + i)];
    final idx = days.indexWhere((x) => x == selected);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: tr('الأسبوع السابق', 'Previous week'),
              onPressed: () => onPick(DateTime(selected.year, selected.month, selected.day - 7)),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
            Expanded(
              child: Text(
                '${first.day}/${first.month} - ${days.last.day}/${days.last.month}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            if (selected != today)
              TextButton(onPressed: () => onPick(today), child: Text(tr('اليوم', 'Today'))),
            IconButton(
              tooltip: tr('الأسبوع التالي', 'Next week'),
              onPressed: () => onPick(DateTime(selected.year, selected.month, selected.day + 7)),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth / 7;
            return SizedBox(
              height: 72,
              child: Stack(
                children: [
                  AnimatedPositionedDirectional(
                    duration: reduceMotion(context) ? Duration.zero : const Duration(milliseconds: 380),
                    curve: Curves.easeOutBack,
                    start: idx * w + 3,
                    top: 0,
                    width: w - 6,
                    height: 72,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: tasksColor, borderRadius: BorderRadius.circular(18), boxShadow: Brand.softShadow(1)),
                    ),
                  ),
                  Row(
                    children: [
                      for (final x in days)
                        SizedBox(
                          width: w,
                          child: _DayCell(
                            day: x,
                            selected: x == selected,
                            today: x == today,
                            summary: DayTasks(x, tasks),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              onPick(x);
                            },
                            ink: scheme.onSurface,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.selected, required this.today, required this.summary, required this.onTap, required this.ink});
  final DateTime day;
  final bool selected, today;
  final DayTasks summary;
  final VoidCallback onTap;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : ink;
    final dot = summary.total == 0
        ? Colors.transparent
        : summary.pending == 0 && summary.missed == 0
            ? const Color(0xFF2F9E44)
            : summary.missed > 0
                ? const Color(0xFFE03131)
                : (selected ? Colors.white : tasksColor);
    return Semantics(
      button: true,
      selected: selected,
      label: '${_weekdayName(day)} ${day.day}، ${tr('${summary.total} مهام', '${summary.total} tasks')}',
      child: PressScale(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_weekdayName(day, short: true), style: TextStyle(fontSize: 11.5, color: fg.withValues(alpha: .8), fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  '${day.day}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: fg, decoration: today && !selected ? TextDecoration.underline : null),
                ),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CatChip extends StatelessWidget {
  const _CatChip({required this.label, required this.color, required this.selected, required this.onTap, this.icon});
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: ChoiceChip(
          selected: selected,
          onSelected: (_) => onTap(),
          showCheckmark: false,
          avatar: icon == null ? null : Icon(icon, size: 18, color: selected ? Colors.white : vivid(color)),
          label: Text(label),
          labelStyle: TextStyle(color: selected ? Colors.white : null, fontWeight: FontWeight.w700),
          selectedColor: vivid(color),
        ),
      );
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.data, required this.task, required this.day});
  final AppData data;
  final TaskItem task;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final cat = TaskCat.of(task.category);
    final st = task.stateOn(day);
    final done = st == TaskState.done, missed = st == TaskState.missed;
    final soft = Brand.inkSoft;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.only(start: 6, end: 4),
        leading: IconButton(
          tooltip: done ? tr('أرجعها غير منتهية', 'Mark not done') : tr('انتهت', 'Done'),
          onPressed: () {
            HapticFeedback.lightImpact();
            data.markTask(task, day, done ? TaskState.pending : TaskState.done);
          },
          icon: missed
              ? Icon(Icons.cancel_rounded, color: vivid(const Color(0xFFE03131)), size: 30)
              : LiquidFillIcon(
                  filled: done,
                  icon: Icons.check_circle_rounded,
                  outlineIcon: Icons.radio_button_unchecked_rounded,
                  size: 30,
                  color: vivid(cat.color),
                ),
        ),
        title: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.w700,
                decoration: done ? TextDecoration.lineThrough : null,
                color: done || missed ? soft : null,
              ),
          child: Text(task.title),
        ),
        subtitle: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(cat.icon, size: 14, color: vivid(cat.color)),
              const SizedBox(width: 3),
              Text(cat.label),
            ]),
            if (task.repeat != TaskRepeat.none)
              Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.repeat_rounded, size: 14), const SizedBox(width: 3), Text(task.repeatLabel())]),
            if (task.remind)
              Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.notifications_active_rounded, size: 14), const SizedBox(width: 3), Text(task.timeLabel())]),
            if (missed) Text(tr('لم أنجزها', 'Not done'), style: TextStyle(color: vivid(const Color(0xFFE03131)), fontWeight: FontWeight.w700)),
          ],
        ),
        onTap: () => showTaskSheet(context, data, edit: task, day: day),
        trailing: PopupMenuButton<String>(
          tooltip: tr('خيارات', 'Options'),
          onSelected: (v) {
            switch (v) {
              case 'done':
                data.markTask(task, day, TaskState.done);
              case 'missed':
                data.markTask(task, day, TaskState.missed);
              case 'clear':
                data.markTask(task, day, TaskState.pending);
              case 'edit':
                showTaskSheet(context, data, edit: task, day: day);
            }
          },
          itemBuilder: (_) => [
            if (!done) PopupMenuItem(value: 'done', child: ListTile(leading: const Icon(Icons.check_circle_rounded), title: Text(tr('انتهت', 'Done')))),
            if (!missed) PopupMenuItem(value: 'missed', child: ListTile(leading: const Icon(Icons.cancel_rounded), title: Text(tr('لم أنجزها', 'Not done')))),
            if (done || missed) PopupMenuItem(value: 'clear', child: ListTile(leading: const Icon(Icons.undo_rounded), title: Text(tr('إلغاء التحديد', 'Clear mark')))),
            PopupMenuItem(value: 'edit', child: ListTile(leading: const Icon(Icons.edit_rounded), title: Text(tr('تعديل', 'Edit')))),
          ],
        ),
      ),
    );
  }
}

/// إضافة مهمة أو تعديلها.
Future<void> showTaskSheet(BuildContext context, AppData d, {TaskItem? edit, DateTime? day}) async {
  final title = TextEditingController(text: edit?.title ?? '');
  final note = TextEditingController(text: edit?.note ?? '');
  var cat = edit?.category ?? 'personal';
  var start = edit?.start ?? TaskItem.dateOnly(day ?? DateTime.now());
  var repeat = edit?.repeat ?? TaskRepeat.none;
  var every = edit?.every ?? 1;
  var remind = edit?.remind ?? false;
  // الساعة الافتراضية: بعد ساعة من الآن (مقرّبة إلى 5 دقائق)، حتى لا يقع التذكير في وقت مضى.
  final soon = DateTime.now().add(const Duration(minutes: 64));
  var time = edit?.timeMin ?? (soon.day == DateTime.now().day ? soon.hour * 60 + soon.minute ~/ 5 * 5 : 23 * 60 + 55);
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        String unit(int n) => switch (repeat) {
              TaskRepeat.daily => tr(n == 1 ? 'يوم' : 'أيام', n == 1 ? 'day' : 'days'),
              TaskRepeat.weekly => tr(n == 1 ? 'أسبوع' : 'أسابيع', n == 1 ? 'week' : 'weeks'),
              _ => tr(n == 1 ? 'شهر' : 'أشهر', n == 1 ? 'month' : 'months'),
            };
        final maxEvery = repeat == TaskRepeat.monthly ? 12.0 : 30.0;
        if (every > maxEvery) every = maxEvery.toInt();
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(edit == null ? tr('مهمة جديدة', 'New task') : tr('تعديل المهمة', 'Edit task'), style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(
                  controller: title,
                  autofocus: edit == null,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(labelText: tr('ما المهمة؟ مثل: أتصل بالبنك', 'What is it? e.g. Call the bank')),
                ),
                const SizedBox(height: 12),
                Text(tr('الفئة', 'Category'), style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final c in TaskCat.all)
                      ChoiceChip(
                        selected: cat == c.key,
                        showCheckmark: false,
                        onSelected: (_) => set(() => cat = c.key),
                        avatar: Icon(c.icon, size: 18, color: cat == c.key ? Colors.white : vivid(c.color)),
                        label: Text(c.label),
                        labelStyle: TextStyle(color: cat == c.key ? Colors.white : null, fontWeight: FontWeight.w700),
                        selectedColor: vivid(c.color),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_rounded),
                  title: Text(repeat == TaskRepeat.none ? tr('اليوم', 'Day') : tr('تبدأ من', 'Starts on')),
                  trailing: Text(_dayTitle(start), style: const TextStyle(fontWeight: FontWeight.w700)),
                  onTap: () async {
                    final p = await showDatePicker(
                      context: ctx,
                      initialDate: start,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (p != null) set(() => start = TaskItem.dateOnly(p));
                  },
                ),
                Text(tr('التكرار', 'Repeat'), style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                GlideSegmentedButton<TaskRepeat>(
                  segments: [
                    ButtonSegment(value: TaskRepeat.none, label: Text(tr('مرة', 'Once'))),
                    ButtonSegment(value: TaskRepeat.daily, label: Text(tr('يومي', 'Daily'))),
                    ButtonSegment(value: TaskRepeat.weekly, label: Text(tr('أسبوعي', 'Weekly'))),
                    ButtonSegment(value: TaskRepeat.monthly, label: Text(tr('شهري', 'Monthly'))),
                  ],
                  selected: {repeat},
                  onSelectionChanged: (s) => set(() {
                    repeat = s.first;
                    every = 1;
                  }),
                ),
                if (repeat != TaskRepeat.none) ...[
                  const SizedBox(height: 14),
                  Text(tr('كل $every ${unit(every)}', 'Every $every ${unit(every)}'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  TiltSlider(
                    value: every.toDouble(),
                    min: 1,
                    max: maxEvery,
                    label: (v) => '${v.round()}',
                    onChanged: (v) => set(() => every = v.round().clamp(1, maxEvery.toInt())),
                  ),
                  if (repeat == TaskRepeat.monthly)
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final n in const [1, 3, 5, 6, 12])
                          ActionChip(
                            label: Text(n == 12 ? tr('كل سنة', 'Yearly') : tr('$n ${n == 1 ? 'شهر' : 'أشهر'}', '$n mo')),
                            onPressed: () => set(() => every = n),
                          ),
                      ],
                    ),
                ],
                const SizedBox(height: 6),
                CoreSwitchTile(
                  contentPadding: EdgeInsets.zero,
                  value: remind,
                  onChanged: (v) => set(() => remind = v),
                  secondary: const Icon(Icons.notifications_active_rounded),
                  title: Text(tr('ذكّرني', 'Remind me')),
                  subtitle: Text(tr('إشعار على الهاتف في الساعة التي تختارها، بلا إنترنت', 'A phone notification at the time you pick, no internet needed')),
                ),
                if (remind)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule_rounded),
                    title: Text(tr('الساعة', 'Time')),
                    trailing: Text(TaskItem(id: '', title: '', start: start, timeMin: time).timeLabel(), style: const TextStyle(fontWeight: FontWeight.w700)),
                    onTap: () async {
                      final p = await showTimePicker(context: ctx, initialTime: TimeOfDay(hour: time ~/ 60, minute: time % 60));
                      if (p != null) set(() => time = p.hour * 60 + p.minute);
                    },
                  ),
                if (remind && _firstReminder(start, repeat, every, time) == null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      tr('هذه الساعة مضت اليوم، فلن يصلك تذكير. اختر ساعة لاحقة.', 'This time has already passed today, so no reminder will come. Pick a later time.'),
                      style: TextStyle(color: Theme.of(ctx).colorScheme.error, fontWeight: FontWeight.w700),
                    ),
                  ),
                TextField(
                  controller: note,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: tr('ملاحظة (اختياري)', 'Note (optional)')),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    if (title.text.trim().isEmpty) {
                      showSnack(ctx, tr('اكتب المهمة أولًا', 'Write the task first'));
                      return;
                    }
                    Navigator.pop(ctx, true);
                  },
                  child: Text(tr('حفظ', 'Save')),
                ),
                if (edit != null) ...[
                  const SizedBox(height: 10),
                  HoldToConfirmButton(
                    label: tr('اضغط مطولًا لحذف المهمة', 'Hold to delete the task'),
                    onConfirmed: () async {
                      Navigator.pop(ctx, false);
                      await d.removeTask(edit);
                      if (context.mounted) showSnack(context, tr('حُذفت المهمة', 'Task deleted'));
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    ),
  );
  if (saved != true) return;
  final t = edit ?? TaskItem(id: newId(), title: '', start: start);
  t
    ..title = title.text.trim()
    ..note = note.text.trim()
    ..category = cat
    ..start = start
    ..repeat = repeat
    ..every = repeat == TaskRepeat.none ? 1 : every
    ..remind = remind
    ..timeMin = time;
  await d.upsertTask(t);
  if (!remind || !context.mounted) return;
  await _afterReminderSaved(context, d, t);
}

/// أول موعد تذكير قادم للمهمة، أو null إن كانت كل مواعيدها قد مضت.
DateTime? _firstReminder(DateTime start, TaskRepeat repeat, int every, int time) {
  final t = TaskItem(id: '', title: '', start: start, repeat: repeat, every: every, timeMin: time);
  final now = DateTime.now();
  for (final day in t.upcoming(now, limit: 3, days: 400)) {
    final at = DateTime(day.year, day.month, day.day, time ~/ 60, time % 60);
    if (at.isAfter(now)) return at;
  }
  return null;
}

/// بعد حفظ مهمة فيها تذكير: نطلب الإذن، ونقول متى يصل التذكير.
Future<void> _afterReminderSaved(BuildContext context, AppData d, TaskItem t) async {
  final r = Reminders.instance;
  final allowed = await r.requestPermission().catchError((_) => false);
  if (!context.mounted) return;
  if (!allowed) {
    showSnack(context, tr('الإشعارات متوقفة لكنّاش، فلن يصلك التذكير. فعّلها من إعدادات الهاتف: التطبيقات ← كنّاش ← الإشعارات.', 'Notifications are off for Kunnash, so no reminder will come. Turn them on in phone settings: Apps → Kunnash → Notifications.'));
    return;
  }
  final store = await LocalStore.open();
  if (!await r.canExact() && !store.getBool('asked_exact_alarm') && context.mounted) {
    await store.setBool('asked_exact_alarm', true);
    if (!context.mounted) return;
    final go = await confirmDialog(
      context,
      title: tr('تذكير في وقته بالضبط', 'Reminders right on time'),
      message: tr(
        'حتى يصلك التذكير في دقيقته، اسمح لكنّاش بـ«المنبهات والتذكيرات» في الصفحة التي ستفتح. بدونها قد يتأخر التذكير بعض الدقائق.',
        'To get reminders on the minute, allow Kunnash "Alarms & reminders" on the page that opens. Without it, reminders may come a few minutes late.',
      ),
      confirmText: tr('افتح الإعدادات', 'Open settings'),
    );
    if (go) {
      await r.requestExactPermission();
      await d.syncTaskReminders(); // نعيد الجدولة بالتوقيت الدقيق إن سُمح به
    }
  }
  if (!context.mounted) return;
  if (!store.getBool('asked_battery') && !await Battery.unrestricted() && context.mounted) {
    await store.setBool('asked_battery', true);
    if (context.mounted) await showReminderHelp(context);
  }
  if (!context.mounted) return;
  final at = _firstReminder(t.start, t.repeat, t.every, t.timeMin);
  if (at == null) {
    showSnack(context, tr('الساعة مضت، فلن يصلك تذكير لهذه المهمة.', 'That time has passed, so this task will not remind you.'));
  } else {
    final today = TaskItem.dateOnly(DateTime.now());
    final dayTxt = TaskItem.dateOnly(at) == today ? tr('اليوم', 'today') : _dayTitle(at);
    showSnack(context, tr('سيصلك التذكير $dayTxt الساعة ${t.timeLabel()}', 'You will be reminded $dayTxt at ${t.timeLabel()}'));
  }
}



/// شرح ما يجعل التذكير يصل والتطبيق مغلق، مع أزرار تفتح الإعدادات المناسبة.
Future<void> showReminderHelp(BuildContext context) async {
  final maker = await Battery.manufacturer();
  final unrestricted = await Battery.unrestricted();
  final exact = await Reminders.instance.canExact();
  final notif = await Reminders.instance.enabled();
  if (!context.mounted) return;
  final honor = maker.contains('honor') || maker.contains('huawei');
  final xiaomi = maker.contains('xiaomi') || maker.contains('redmi') || maker.contains('poco');
  final oppo = maker.contains('oppo') || maker.contains('realme') || maker.contains('oneplus') || maker.contains('vivo');
  final extra = honor
      ? tr('في هاتفك (هونر/هواوي): الإعدادات ← التطبيقات ← تشغيل التطبيقات ← كنّاش ← «إدارة يدوية» وفعّل الثلاثة: التشغيل التلقائي، والتشغيل الثانوي، والتشغيل في الخلفية.',
          'On your phone (Honor/Huawei): Settings → Apps → App launch → Kunnash → Manage manually, and turn on all three.')
      : xiaomi
          ? tr('في هاتفك (شاومي): معلومات التطبيق ← توفير البطارية ← «بلا قيود»، وفعّل «التشغيل التلقائي».',
              'On your phone (Xiaomi): App info → Battery saver → No restrictions, and turn on Autostart.')
          : oppo
              ? tr('في هاتفك: معلومات التطبيق ← البطارية ← اسمح بالنشاط في الخلفية والتشغيل التلقائي.',
                  'On your phone: App info → Battery → allow background activity and auto launch.')
              : tr('اختر كنّاش في قائمة البطارية ثم «غير مقيّد» أو «عدم التحسين».', 'Pick Kunnash in the battery list, then Unrestricted / Don\'t optimize.');
  Widget row(bool ok, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(ok ? Icons.check_circle_rounded : Icons.error_rounded, size: 20, color: ok ? const Color(0xFF2F9E44) : const Color(0xFFE8590C)),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ]),
      );
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(tr('ليصلك التذكير والتطبيق مغلق', 'Get reminders with the app closed')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row(notif, tr('الإشعارات مسموحة', 'Notifications allowed')),
            row(exact, tr('«المنبهات والتذكيرات» مسموحة', '"Alarms & reminders" allowed')),
            row(unrestricted, tr('البطارية: كنّاش غير مقيّد', 'Battery: Kunnash unrestricted')),
            const SizedBox(height: 8),
            Text(tr('بعض الهواتف تؤخر تذكيرات التطبيق المغلق حتى تفتحه. اسمح لكنّاش بالعمل في الخلفية مرة واحدة:', 'Some phones hold reminders of a closed app until you open it. Allow Kunnash to run in the background once:')),
            const SizedBox(height: 6),
            Text(extra, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('لاحقًا', 'Later'))),
        if (!exact)
          TextButton(
            onPressed: () => Reminders.instance.requestExactPermission(),
            child: Text(tr('المنبهات', 'Alarms')),
          ),
        TextButton(
          onPressed: () => Battery.openAppSettings(),
          child: Text(tr('معلومات التطبيق', 'App info')),
        ),
        FilledButton(
          onPressed: () => Battery.openBatterySettings(),
          child: Text(tr('إعدادات البطارية', 'Battery settings')),
        ),
      ],
    ),
  );
}
