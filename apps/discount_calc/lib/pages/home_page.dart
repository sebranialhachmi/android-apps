import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../calc.dart';
import '../config.dart';

String _n(double v) => Fmt.number(double.parse(v.toStringAsFixed(2)));

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int _tab = widget.store.getInt('tab');

  @override
  Widget build(BuildContext context) {
    const titles = ['السعر بعد الخصم', 'النسبة المئوية', 'الزيادة والنقص'];
    return AdScaffold(
      appBar: AppBar(title: Text(titles[_tab]), actions: [SettingsButton(config: appConfig)]),
      body: KeyedSubtree(
        key: ValueKey(_tab),
        child: switch (_tab) {
          0 => DiscountTab(store: widget.store),
          1 => const PercentTab(),
          _ => const ChangeTab(),
        },
      ),
      bottomBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          widget.store.setInt('tab', i);
          setState(() => _tab = i);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.sell_outlined), selectedIcon: Icon(Icons.sell_rounded), label: 'الخصم'),
          NavigationDestination(icon: Icon(Icons.percent_outlined), selectedIcon: Icon(Icons.percent_rounded), label: 'النسبة'),
          NavigationDestination(icon: Icon(Icons.trending_up_outlined), selectedIcon: Icon(Icons.trending_up_rounded), label: 'التغيّر'),
        ],
      ),
    );
  }
}

class _Num extends StatelessWidget {
  const _Num({required this.controller, required this.label, this.suffix, required this.onChanged});
  final TextEditingController controller;
  final String label;
  final String? suffix;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    textDirection: TextDirection.ltr,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩.,٫]'))],
    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    decoration: InputDecoration(labelText: label, suffixText: suffix),
    onChanged: (_) => onChanged(),
  );
}

class _Big extends StatelessWidget {
  const _Big({required this.title, required this.value, this.sub});
  final String title;
  final String value;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, textAlign: TextAlign.center, style: t.titleSmall?.copyWith(color: Colors.white70)),
          const SizedBox(height: 4),
          FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: t.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800))),
          if (sub != null) Text(sub!, textAlign: TextAlign.center, style: t.titleSmall?.copyWith(color: Colors.white)),
        ],
      ),
    );
  }
}

// ———— الخصم ————

class DiscountTab extends StatefulWidget {
  const DiscountTab({super.key, required this.store});
  final LocalStore store;

  @override
  State<DiscountTab> createState() => _DiscountTabState();
}

class _DiscountTabState extends State<DiscountTab> {
  final _price = TextEditingController();
  final _pct = TextEditingController();
  final _extra = TextEditingController();
  late final _tax = TextEditingController(text: widget.store.getString('tax') ?? '');
  late bool _withTax = widget.store.getBool('with_tax');
  bool _showExtra = false;

  @override
  Widget build(BuildContext context) {
    final price = Fmt.parse(_price.text);
    final pct = (Fmt.parse(_pct.text) ?? 0).clamp(0, 100).toDouble();
    final extra = (Fmt.parse(_extra.text) ?? 0).clamp(0, 100).toDouble();
    final tax = _withTax ? (Fmt.parse(_tax.text) ?? 0) : 0.0;
    final r = price == null ? null : discount(price, pct, extraPct: _showExtra ? extra : 0, taxPct: tax);
    final totalPct = r == null || r.original == 0 ? 0.0 : r.saved / r.original * 100;
    void up() => setState(() {});
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _Big(
          title: _withTax ? 'تدفع مع الضريبة' : 'السعر بعد الخصم',
          value: r == null ? '--' : Fmt.money(double.parse((_withTax ? r.total : r.afterDiscount).toStringAsFixed(2))),
          sub: r == null || r.saved == 0 ? null : 'وفّرت ${Fmt.money(double.parse(r.saved.toStringAsFixed(2)))} (${_n(totalPct)}%)',
        ),
        const SizedBox(height: 14),
        _Num(controller: _price, label: 'السعر الأصلي', suffix: Fmt.currency, onChanged: up),
        const SizedBox(height: 10),
        _Num(controller: _pct, label: 'نسبة الخصم', suffix: '%', onChanged: up),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final p in [10, 15, 20, 25, 30, 40, 50, 70])
              ChoiceChip(
                label: Text('$p%'),
                selected: pct == p,
                onSelected: (_) => setState(() => _pct.text = '$p'),
              ),
          ],
        ),
        const SizedBox(height: 6),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _showExtra,
          onChanged: (v) => setState(() => _showExtra = v),
          title: const Text('خصم إضافي فوق الخصم'),
          subtitle: const Text('مثل 50% ثم 20% إضافية'),
        ),
        if (_showExtra) _Num(controller: _extra, label: 'الخصم الإضافي', suffix: '%', onChanged: up),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _withTax,
          onChanged: (v) {
            widget.store.setBool('with_tax', v);
            setState(() => _withTax = v);
          },
          title: const Text('أضف الضريبة'),
        ),
        if (_withTax)
          _Num(
            controller: _tax,
            label: 'نسبة الضريبة في بلدك',
            suffix: '%',
            onChanged: () {
              widget.store.setString('tax', _tax.text);
              up();
            },
          ),
        if (r != null) ...[
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  InfoRow('السعر الأصلي', Fmt.money(r.original)),
                  InfoRow('قيمة الخصم', '− ${Fmt.money(double.parse(r.saved.toStringAsFixed(2)))}'),
                  InfoRow('بعد الخصم', Fmt.money(double.parse(r.afterDiscount.toStringAsFixed(2)))),
                  if (_withTax) InfoRow('الضريبة', '+ ${Fmt.money(double.parse(r.tax.toStringAsFixed(2)))}'),
                  if (_withTax) InfoRow('المجموع', Fmt.money(double.parse(r.total.toStringAsFixed(2))), bold: true),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => setState(() {
            _price.clear();
            _pct.clear();
            _extra.clear();
          }),
          icon: const Icon(Icons.restart_alt_rounded),
          label: const Text('تصفير'),
        ),
      ],
    );
  }
}

// ———— النسبة ————

class PercentTab extends StatefulWidget {
  const PercentTab({super.key});

  @override
  State<PercentTab> createState() => _PercentTabState();
}

class _PercentTabState extends State<PercentTab> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  final _c = TextEditingController();
  final _d = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final a = Fmt.parse(_a.text), b = Fmt.parse(_b.text), c = Fmt.parse(_c.text), d = Fmt.parse(_d.text);
    final r1 = a == null || b == null ? null : percentOf(a, b);
    final r2 = c == null || d == null ? null : whatPercent(c, d);
    void up() => setState(() {});
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text('كم يساوي ؟% من عدد', style: t.titleMedium),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _Num(controller: _a, label: 'النسبة', suffix: '%', onChanged: up)),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('من')),
          Expanded(child: _Num(controller: _b, label: 'العدد', onChanged: up)),
        ]),
        const SizedBox(height: 10),
        _Big(title: 'النتيجة', value: r1 == null ? '--' : _n(r1)),
        const SizedBox(height: 24),
        Text('عدد كم بالمئة من عدد آخر', style: t.titleMedium),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _Num(controller: _c, label: 'الجزء', onChanged: up)),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('من')),
          Expanded(child: _Num(controller: _d, label: 'الكل', onChanged: up)),
        ]),
        const SizedBox(height: 10),
        _Big(title: 'النسبة', value: r2 == null ? '--' : '${_n(r2)}%'),
      ],
    );
  }
}

// ———— الزيادة والنقص ————

class ChangeTab extends StatefulWidget {
  const ChangeTab({super.key});

  @override
  State<ChangeTab> createState() => _ChangeTabState();
}

class _ChangeTabState extends State<ChangeTab> {
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _base = TextEditingController();
  final _pct = TextEditingController();
  final _after = TextEditingController();
  final _afterPct = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final o = Fmt.parse(_old.text), n = Fmt.parse(_new.text);
    final ch = o == null || n == null ? null : change(o, n);
    final base = Fmt.parse(_base.text), p = Fmt.parse(_pct.text);
    final after = Fmt.parse(_after.text), ap = Fmt.parse(_afterPct.text);
    final orig = after == null || ap == null ? null : originalFrom(after, ap);
    void up() => setState(() {});
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text('نسبة التغيّر بين قيمتين', style: t.titleMedium),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _Num(controller: _old, label: 'القديمة', onChanged: up)),
          const SizedBox(width: 10),
          Expanded(child: _Num(controller: _new, label: 'الجديدة', onChanged: up)),
        ]),
        const SizedBox(height: 10),
        _Big(
          title: ch == null ? 'التغيّر' : (ch >= 0 ? 'زيادة' : 'نقص'),
          value: ch == null ? '--' : '${_n(ch.abs())}%',
        ),
        const SizedBox(height: 24),
        Text('زد أو أنقص عددًا بنسبة', style: t.titleMedium),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _Num(controller: _base, label: 'العدد', onChanged: up)),
          const SizedBox(width: 10),
          Expanded(child: _Num(controller: _pct, label: 'النسبة', suffix: '%', onChanged: up)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: StatTile(icon: Icons.trending_up_rounded, label: 'بعد الزيادة', value: base == null || p == null ? '--' : _n(base * (1 + p / 100)))),
          const SizedBox(width: 10),
          Expanded(child: StatTile(icon: Icons.trending_down_rounded, label: 'بعد النقص', value: base == null || p == null ? '--' : _n(base * (1 - p / 100)))),
        ]),
        const SizedBox(height: 24),
        Text('السعر قبل الخصم', style: t.titleMedium),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _Num(controller: _after, label: 'السعر بعد الخصم', onChanged: up)),
          const SizedBox(width: 10),
          Expanded(child: _Num(controller: _afterPct, label: 'الخصم', suffix: '%', onChanged: up)),
        ]),
        const SizedBox(height: 10),
        _Big(title: 'السعر الأصلي كان', value: orig == null ? '--' : _n(orig)),
      ],
    );
  }
}
