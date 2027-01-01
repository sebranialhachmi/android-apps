import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/app_data.dart';
import '../data/debts.dart';
import 'ui.dart';

Color get _gaveColor => vivid(const Color(0xFF2F9E44));
Color get _gotColor => vivid(const Color(0xFFE03131));

class DebtsTab extends StatelessWidget {
  const DebtsTab({super.key, required this.data});
  final AppData data;

  @override
  Widget build(BuildContext context) {
    final l = data.ledger;
    final people = [...l.people]..sort((a, b) => l.lastActivity(b).compareTo(l.lastActivity(a)));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Row(
          children: [
            Expanded(
              child: _Total(label: tr('لك عند الناس', 'Owed to you'), value: l.totalToReceive, color: _gaveColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Total(label: tr('عليك للناس', 'You owe'), value: l.totalToPay, color: _gotColor),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (people.isEmpty)
          EmptyState(
            icon: Icons.people_alt_rounded,
            title: tr('لا ديون مسجلة', 'No debts yet'),
            subtitle: tr('أضف شخصًا وسجّل ما أعطيته أو أخذته منه.', 'Add a person and record what you lent or borrowed.'),
          )
        else
          for (final p in people) _PersonTile(data: data, person: p),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value, required this.color});
  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(gradient: Brand.gradientOf(color), borderRadius: BorderRadius.circular(20)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            Fmt.money(value),
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({required this.data, required this.person});
  final AppData data;
  final Person person;

  @override
  Widget build(BuildContext context) {
    final b = data.ledger.balanceOf(person.id);
    final color = b > 0 ? _gaveColor : (b < 0 ? _gotColor : Brand.inkSoft);
    return Card(
      child: ListTile(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PersonPage(data: data, person: person),
          ),
        ),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: .14),
          foregroundColor: color,
          child: Text(person.name.isEmpty ? '?' : person.name.characters.first, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        title: Text(person.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text([
          b == 0 ? tr('خالص', 'Settled') : (b > 0 ? tr('لك عنده', 'Owes you') : tr('عليك له', 'You owe')),
          if (person.hasPlan && b.abs() > 0.005) tr('دفعة ${Fmt.money(person.planAmount)} يوم ${person.planDay}', '${Fmt.money(person.planAmount)} on day ${person.planDay}'),
        ].join(' · ')),
        trailing: Text(
          Fmt.money(b.abs()),
          style: TextStyle(fontWeight: FontWeight.w800, color: color),
        ),
      ),
    );
  }
}

Future<void> showPersonSheet(BuildContext context, AppData d, {Person? edit}) async {
  final name = TextEditingController(text: edit?.name ?? '');
  final phone = TextEditingController(text: edit?.phone ?? '');
  final amount = TextEditingController();
  final note = TextEditingController();
  var kind = DebtKind.gave;
  var wallet = true;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(edit == null ? tr('شخص جديد', 'New person') : tr('تعديل', 'Edit'), style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: name,
                autofocus: true,
                decoration: InputDecoration(labelText: tr('الاسم', 'Name')),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: tr('رقم الجوال (اختياري)', 'Phone (optional)')),
              ),
              if (edit == null) ...[
                const SizedBox(height: 16),
                // الدين الأول مباشرة، بلا الدخول إلى صفحة الشخص.
                GlideSegmentedButton<DebtKind>(
                  segments: [
                    ButtonSegment(value: DebtKind.gave, label: Text(tr('أعطيته', 'I gave'))),
                    ButtonSegment(value: DebtKind.got, label: Text(tr('أعطاني', 'He gave me'))),
                  ],
                  selected: {kind},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => set(() => kind = s.first),
                ),
                const SizedBox(height: 10),
                AmountField(controller: amount, color: kind == DebtKind.gave ? _gaveColor : _gotColor),
                const SizedBox(height: 10),
                TextField(controller: note, decoration: InputDecoration(labelText: tr('ملاحظة (اختياري)', 'Note (optional)'))),
                CoreSwitchTile(
                  contentPadding: EdgeInsets.zero,
                  value: wallet,
                  onChanged: (v) => set(() => wallet = v),
                  title: Text(
                    kind == DebtKind.gave
                        ? tr('خرج المبلغ من رصيدي', 'It came out of my balance')
                        : tr('دخل المبلغ في رصيدي', 'It went into my balance'),
                  ),
                ),
                Text(tr('اترك المبلغ فارغًا إن أردت إضافة الشخص فقط.', 'Leave the amount empty to add the person only.'),
                    style: Theme.of(ctx).textTheme.bodySmall),
              ],
              const SizedBox(height: 14),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('حفظ', 'Save'))),
            ],
          ),
        ),
      ),
    ),
  );
  if (ok != true || name.text.trim().isEmpty) return;
  if (edit == null) {
    final p = Person(name: name.text.trim(), phone: phone.text.trim());
    d.ledger.people.add(p);
    final v = Fmt.parse(amount.text) ?? 0;
    if (v > 0) {
      d.ledger.entries.add(DebtEntry(personId: p.id, kind: kind, amount: v, note: note.text.trim(), wallet: wallet));
    }
  } else {
    edit
      ..name = name.text.trim()
      ..phone = phone.text.trim();
  }
  await d.save();
}

class PersonPage extends StatelessWidget {
  const PersonPage({super.key, required this.data, required this.person});
  final AppData data;
  final Person person;

  Future<void> _entry(BuildContext context, DebtKind kind, {DebtEntry? edit}) async {
    final amount = TextEditingController(text: edit == null ? '' : Fmt.number(edit.amount));
    final note = TextEditingController(text: edit?.note ?? '');
    var wallet = edit?.wallet ?? true;
    double? before;
    var k = edit?.kind ?? kind;
    final res = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlideSegmentedButton<DebtKind>(
                segments: [
                  ButtonSegment(value: DebtKind.gave, label: Text(tr('أعطيته', 'I gave'))),
                  ButtonSegment(value: DebtKind.got, label: Text(tr('أخذت منه', 'I got'))),
                ],
                selected: {k},
                onSelectionChanged: (s) => set(() => k = s.first),
              ),
              const SizedBox(height: 12),
              AmountField(controller: amount, autofocus: edit == null, color: k == DebtKind.gave ? _gaveColor : _gotColor),
              const SizedBox(height: 10),
              TextField(
                controller: note,
                decoration: InputDecoration(labelText: tr('ملاحظة', 'Note')),
              ),
              CoreSwitchTile(
                contentPadding: EdgeInsets.zero,
                value: wallet,
                onChanged: (v) => set(() => wallet = v),
                title: Text(
                  k == DebtKind.gave
                      ? tr('خرج المبلغ من رصيدي', 'It came out of my balance')
                      : tr('دخل المبلغ في رصيدي', 'It went into my balance'),
                ),
                subtitle: Text(tr('اطفئه إذا كانت بضاعة وليس نقدًا.', 'Turn off if it was goods, not cash.')),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (edit != null) ...[
                    IconButton.outlined(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => Navigator.pop(ctx, 'delete')),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton(onPressed: () => Navigator.pop(ctx, 'save'), child: Text(tr('حفظ', 'Save'))),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (res == 'delete' && edit != null) {
      data.ledger.entries.remove(edit);
    } else if (res == 'save') {
      final v = Fmt.parse(amount.text) ?? 0;
      if (v <= 0) return;
      before = data.ledger.balanceOf(person.id);
      if (edit == null) {
        data.ledger.entries.add(DebtEntry(personId: person.id, kind: k, amount: v, note: note.text.trim(), wallet: wallet));
      } else {
        edit
          ..kind = k
          ..amount = v
          ..note = note.text.trim()
          ..wallet = wallet;
      }
    } else {
      return;
    }
    await data.save();
    if (before != null && before.abs() > 0.005 && data.ledger.balanceOf(person.id).abs() < 0.005 && context.mounted) {
      await celebrate(
        context,
        tr('تسوّى الحساب مع ${person.name}', 'All settled with ${person.name}'),
        tr('لا لك ولا عليك. ما أجمل الحساب الصافي!', 'Nobody owes anybody. Clean slate!'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        final b = data.ledger.balanceOf(person.id);
        final entries = data.ledger.entriesOf(person.id);
        final wa = whatsappNumber(person.phone, defaultCountryCode: dialCodeByCurrency[data.profile.currency] ?? '');
        return Scaffold(
          appBar: GradientAppBarFrame(
            child: AppBar(
              title: Text(person.name),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit_rounded),
                  tooltip: tr('تعديل', 'Edit'),
                  onPressed: () => showPersonSheet(context, data, edit: person),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded),
                  tooltip: tr('حذف', 'Delete'),
                  onPressed: () async {
                    final ok = await confirmDialog(
                      context,
                      title: tr('حذف ${person.name} وكل ما سُجّل له؟', 'Delete ${person.name} and all entries?'),
                      destructive: true,
                      confirmText: tr('حذف', 'Delete'),
                    );
                    if (!ok) return;
                    data.ledger.removePerson(person.id);
                    await data.save();
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              HeroCard(
                color: b >= 0 ? _gaveColor : _gotColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b == 0 ? tr('الحساب خالص', 'All settled') : (b > 0 ? tr('لك عنده', 'Owes you') : tr('عليك له', 'You owe')),
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Text(
                      Fmt.money(b.abs()),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: _gaveColor),
                      onPressed: () => _entry(context, DebtKind.gave),
                      child: Text(tr('أعطيته', 'I gave')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: _gotColor),
                      onPressed: () => _entry(context, DebtKind.got),
                      child: Text(tr('أخذت منه', 'I got')),
                    ),
                  ),
                ],
              ),
              if (wa != null && b > 0) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.chat_rounded),
                  label: Text(tr('تذكير عبر واتساب', 'Remind on WhatsApp')),
                  onPressed: () {
                    final msg = tr(
                      'السلام عليكم ${person.name}، تذكير لطيف بالمبلغ المتبقي: ${Fmt.money(b)}. شكرًا لك.',
                      'Hi ${person.name}, a friendly reminder about the remaining amount: ${Fmt.money(b)}. Thank you.',
                    );
                    launchUrl(Uri.parse('https://wa.me/$wa?text=${Uri.encodeComponent(msg)}'), mode: LaunchMode.externalApplication);
                  },
                ),
              ],
              const SizedBox(height: 12),
              _PlanCard(data: data, person: person, balance: b, whatsapp: wa),
              const SizedBox(height: 16),
              for (final e in entries)
                Card(
                  child: ListTile(
                    onTap: () => _entry(context, e.kind, edit: e),
                    leading: ColorBadge(
                      icon: e.kind == DebtKind.gave ? Icons.call_made_rounded : Icons.call_received_rounded,
                      color: e.kind == DebtKind.gave ? _gaveColor : _gotColor,
                    ),
                    title: Text(
                      e.kind == DebtKind.gave ? tr('أعطيته', 'I gave') : tr('أخذت منه', 'I got'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text([Fmt.date(e.date), if (e.note.isNotEmpty) e.note].join(' · ')),
                    trailing: Text(Fmt.money(e.amount), style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}


/// بطاقة خطة الدفعات: تقسيم الدين على دفعات شهرية مع تذكير بكل دفعة.
class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.data, required this.person, required this.balance, required this.whatsapp});
  final AppData data;
  final Person person;
  final double balance;
  final String? whatsapp;

  @override
  Widget build(BuildContext context) {
    final p = person;
    final left = balance.abs();
    if (!p.hasPlan) {
      if (left < 0.005) return const SizedBox.shrink();
      return OutlinedButton.icon(
        icon: const Icon(Icons.calendar_month_rounded),
        label: Text(tr('قسّم الدين على دفعات شهرية', 'Split into monthly instalments')),
        onPressed: () => showPlanSheet(context, data, person, balance),
      );
    }
    final parts = planSchedule(left, p.planAmount);
    final next = _nextPlanDate(p, DateTime.now(), data.ledger.paidThisMonth(p, DateTime.now()));
    final owedToMe = balance >= 0;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              const ColorBadge(icon: Icons.calendar_month_rounded, color: Color(0xFF7950F2)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr('${Fmt.money(p.planAmount)} كل شهر، يوم ${p.planDay}', '${Fmt.money(p.planAmount)} a month, on day ${p.planDay}'),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(
                    left < 0.005
                        ? tr('اكتملت الدفعات', 'All instalments paid')
                        : tr('بقي ${parts.length} ${parts.length == 1 ? 'دفعة' : 'دفعات'} · الدفعة القادمة ${Fmt.date(next)}', '${parts.length} left · next on ${Fmt.date(next)}'),
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ]),
              ),
              IconButton(
                tooltip: tr('تعديل الخطة', 'Edit plan'),
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => showPlanSheet(context, data, person, balance),
              ),
            ]),
            if (left > 0.005) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: _planProgress(data, p, left),
                  color: const Color(0xFF7950F2),
                  backgroundColor: const Color(0x227950F2),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                p.planRemind
                    ? (owedToMe
                        ? tr('أذكّرك يوم ${p.planDay} الساعة 10 صباحًا أن تطلب منه الدفعة.', 'I remind you on day ${p.planDay} at 10 AM to ask for it.')
                        : tr('أذكّرك يوم ${p.planDay} الساعة 10 صباحًا أن ترسل له الدفعة.', 'I remind you on day ${p.planDay} at 10 AM to send it.'))
                    : tr('التذكير متوقف لهذه الخطة.', 'Reminders are off for this plan.'),
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
              ),
              if (owedToMe && whatsapp != null) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.chat_rounded),
                  label: Text(tr('اطلب الدفعة عبر واتساب', 'Ask for it on WhatsApp')),
                  onPressed: () {
                    final amt = parts.isEmpty ? left : parts.first;
                    final msg = tr(
                      'السلام عليكم ${p.name}، تذكير لطيف بدفعة هذا الشهر: ${Fmt.money(amt)}. المتبقي الكلي ${Fmt.money(left)}. شكرًا لك.',
                      'Hi ${p.name}, a friendly reminder of this month\'s instalment: ${Fmt.money(amt)}. Total left ${Fmt.money(left)}. Thank you.',
                    );
                    launchUrl(Uri.parse('https://wa.me/$whatsapp?text=${Uri.encodeComponent(msg)}'), mode: LaunchMode.externalApplication);
                  },
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

double _planProgress(AppData d, Person p, double left) {
  // ما سُدّد منذ بدء الديون مقارنة بأكبر مبلغ وصل إليه الحساب.
  var run = 0.0, peak = 0.0;
  final es = d.ledger.entries.where((e) => e.personId == p.id).toList()..sort((a, b) => a.date.compareTo(b.date));
  for (final e in es) {
    run += e.signed;
    if (run.abs() > peak) peak = run.abs();
  }
  if (peak <= 0) return 0;
  return (1 - left / peak).clamp(0.0, 1.0);
}

DateTime _nextPlanDate(Person p, DateTime now, bool paidThisMonth) {
  final thisMonth = DateTime(now.year, now.month, p.planDay, 10);
  if (thisMonth.isAfter(now) && !paidThisMonth) return thisMonth;
  return DateTime(now.year, now.month + 1, p.planDay, 10);
}

/// نافذة إنشاء أو تعديل خطة الدفعات.
Future<void> showPlanSheet(BuildContext context, AppData d, Person p, double balance) async {
  final left = balance.abs();
  final amount = TextEditingController(text: p.hasPlan ? Fmt.number(p.planAmount) : '');
  var day = p.hasPlan ? p.planDay : DateTime.now().day.clamp(1, 28);
  var remind = p.hasPlan ? p.planRemind : true;
  final res = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        final v = Fmt.parse(amount.text) ?? 0;
        final n = planSchedule(left, v).length;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(tr('تقسيم على دفعات', 'Instalment plan'), style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  balance >= 0
                      ? tr('لك عند ${p.name} ${Fmt.money(left)}. اختر مبلغ كل دفعة وأذكّرك كل شهر أن تطلبها منه.', '${p.name} owes you ${Fmt.money(left)}. Pick the monthly amount and I remind you to ask.')
                      : tr('عليك لـ${p.name} ${Fmt.money(left)}. اختر مبلغ كل دفعة وأذكّرك كل شهر أن ترسلها.', 'You owe ${p.name} ${Fmt.money(left)}. Pick the monthly amount and I remind you to send it.'),
                  style: TextStyle(color: Theme.of(ctx).colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amount,
                  autofocus: !p.hasPlan,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => set(() {}),
                  decoration: InputDecoration(labelText: tr('مبلغ كل دفعة شهرية', 'Monthly instalment'), suffixText: Fmt.currency),
                ),
                if (n > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(tr('$n ${n == 1 ? 'دفعة' : 'دفعات'} حتى يُقفل الحساب', '$n instalments until settled'),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                const SizedBox(height: 14),
                Text(tr('يوم الدفعة في الشهر: $day', 'Day of the month: $day')),
                TiltSlider(
                  value: day.toDouble(),
                  min: 1,
                  max: 28,
                  label: (x) => '${x.round()}',
                  onChanged: (x) => set(() => day = x.round().clamp(1, 28)),
                ),
                CoreSwitchTile(
                  contentPadding: EdgeInsets.zero,
                  value: remind,
                  onChanged: (x) => set(() => remind = x),
                  title: Text(tr('ذكّرني بكل دفعة', 'Remind me of each instalment')),
                  subtitle: Text(tr('إشعار على هاتفك فقط، لا يُرسل شيء للشخص.', 'A notification on your phone only; nothing is sent to them.')),
                ),
                const SizedBox(height: 8),
                FilledButton(onPressed: v > 0 ? () => Navigator.pop(ctx, 'save') : null, child: Text(tr('حفظ الخطة', 'Save plan'))),
                if (p.hasPlan) ...[
                  const SizedBox(height: 10),
                  HoldToConfirmButton(label: tr('اضغط مطولًا لحذف الخطة', 'Hold to delete plan'), onConfirmed: () => Navigator.pop(ctx, 'delete')),
                ],
              ],
            ),
          ),
        );
      },
    ),
  );
  if (res == 'delete') {
    p.planAmount = 0;
  } else if (res == 'save') {
    final v = Fmt.parse(amount.text) ?? 0;
    if (v <= 0) return;
    p
      ..planAmount = v
      ..planDay = day
      ..planRemind = remind;
  } else {
    return;
  }
  await d.save();
  if (res == 'save' && remind && context.mounted) {
    await Reminders.instance.requestPermission().catchError((_) => false);
  }
}
