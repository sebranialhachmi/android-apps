import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../config.dart';
import '../tariff.dart';
import 'appliances_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late bool _fromReadings = widget.store.getBool('readings');
  late String _cat = widget.store.getString('cat') ?? 'res';
  late int _fee = widget.store.getInt('fee');
  final _kwh = TextEditingController();
  late final _prev = TextEditingController(text: widget.store.getString('prev') ?? '');
  final _curr = TextEditingController();
  final _days = TextEditingController(text: '30');

  @override
  void dispose() {
    for (final c in [_kwh, _prev, _curr, _days]) {
      c.dispose();
    }
    super.dispose();
  }

  Category get _category => categories.firstWhere((c) => c.id == _cat, orElse: () => categories.first);

  double get _consumption {
    if (_fromReadings) {
      final a = Fmt.parse(_prev.text) ?? 0;
      final b = Fmt.parse(_curr.text) ?? 0;
      return b > a ? b - a : 0;
    }
    return Fmt.parse(_kwh.text) ?? 0;
  }

  int get _periodDays {
    final d = Fmt.parse(_days.text)?.round() ?? 30;
    return d < 1 ? 30 : (d > 62 ? 62 : d);
  }

  Bill get _bill => calcBill(_consumption, _category, meterFees[_fee].$2, days: _periodDays);

  String _summary(Bill b) {
    final lines = [
      'فاتورة الكهرباء التقديرية (${_category.name})',
      'الاستهلاك: ${Fmt.integer(b.kwh)} كيلوواط ساعة',
      for (final l in b.lines) '${Fmt.integer(l.kwh)} × ${Fmt.number(l.rate * 100)} هللة = ${Fmt.money(l.cost)}',
      'رسوم العداد: ${Fmt.money(b.feeForPeriod)}',
      'الضريبة 15%: ${Fmt.money(b.vat)}',
      'الإجمالي: ${Fmt.money(b.total)}',
      '',
      'محسوبة بتطبيق ${appConfig.appName}',
    ];
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final b = _bill;
    final t = Theme.of(context).textTheme;
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [SettingsButton(config: appConfig)],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
        HeroCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.bolt_rounded),
              const SizedBox(width: 6),
              Flexible(child: Text('الفاتورة التقديرية', style: t.titleMedium?.copyWith(color: Colors.white))),
            ]),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(Fmt.money(b.total),
                  style: t.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 6),
            Text('${Fmt.integer(b.kwh)} كيلوواط ساعة · ${_category.name} · ${b.days} يومًا',
                style: t.bodyMedium?.copyWith(color: Colors.white70)),
          ]),
        ),
        const SizedBox(height: 18),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('الاستهلاك'), icon: Icon(Icons.bolt_rounded)),
            ButtonSegment(value: true, label: Text('قراءة العداد'), icon: Icon(Icons.speed_rounded)),
          ],
          selected: {_fromReadings},
          onSelectionChanged: (s) {
            widget.store.setBool('readings', s.first);
            setState(() => _fromReadings = s.first);
          },
        ),
        const SizedBox(height: 14),
        if (_fromReadings)
          Row(children: [
            Expanded(
              child: TextField(
                controller: _prev,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'القراءة السابقة'),
                onChanged: (v) {
                  widget.store.setString('prev', v);
                  setState(() {});
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _curr,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'القراءة الحالية'),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ])
        else
          TextField(
            controller: _kwh,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: t.headlineSmall,
            decoration: const InputDecoration(labelText: 'الاستهلاك', suffixText: 'كيلوواط ساعة'),
            onChanged: (_) => setState(() {}),
          ),
        const SizedBox(height: 16),
        const SectionTitle('نوع الاشتراك'),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in categories)
            ChoiceChip(
              label: Text(c.name),
              selected: c.id == _cat,
              onSelected: (_) {
                widget.store.setString('cat', c.id);
                setState(() => _cat = c.id);
              },
            ),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            flex: 3,
            child: DropdownButtonFormField<int>(
              initialValue: _fee,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'سعة القاطع'),
              items: [
                for (var i = 0; i < meterFees.length; i++)
                  DropdownMenuItem(value: i, child: Text(meterFees[i].$1, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) {
                if (v == null) return;
                widget.store.setInt('fee', v);
                setState(() => _fee = v);
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: TextField(
              controller: _days,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'أيام الفاتورة'),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ]),
        const SizedBox(height: 18),
        const SectionTitle('تفاصيل الفاتورة'),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              if (b.lines.isEmpty) const InfoRow('الاستهلاك', '0'),
              for (var i = 0; i < b.lines.length; i++)
                InfoRow(
                  'الشريحة ${i + 1}: ${Fmt.integer(b.lines[i].kwh)} × ${Fmt.number(b.lines[i].rate * 100)} هللة',
                  Fmt.money(b.lines[i].cost),
                ),
              InfoRow('رسوم العداد والفاتورة', Fmt.money(b.feeForPeriod)),
              InfoRow('ضريبة القيمة المضافة 15%', Fmt.money(b.vat)),
              const Divider(height: 20),
              InfoRow('الإجمالي', Fmt.money(b.total), bold: true, color: Brand.greenDark),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.share_rounded),
              label: const Text('مشاركة'),
              onPressed: () => SharePlus.instance.share(ShareParams(text: _summary(b))),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              icon: const Icon(Icons.ac_unit_rounded),
              label: const Text('استهلاك أجهزتي'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AppliancesPage(store: widget.store, category: _category, fee: meterFees[_fee].$2)),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 14),
        Text(
          'الشريحة الأولى حتى 6000 كيلوواط لكل 30 يومًا، وتتغير مع عدد أيام الفاتورة.',
          style: t.bodySmall?.copyWith(color: Brand.inkSoft),
          textAlign: TextAlign.center,
        ),
      ]),
    );
  }
}
