import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../config.dart';
import '../loan.dart';
import 'schedule_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: AdScaffold(
        appBar: AppBar(
          title: Text(appConfig.appName),
          actions: [SettingsButton(config: appConfig)],
          bottom: const TabBar(tabs: [
            Tab(text: 'القسط الشهري', icon: Icon(Icons.calculate_rounded)),
            Tab(text: 'كم أقدر أتموّل؟', icon: Icon(Icons.account_balance_wallet_rounded)),
          ]),
        ),
        body: TabBarView(children: [
          InstallmentTab(store: store),
          AffordTab(store: store),
        ]),
      ),
    );
  }
}

/// حقول مشتركة: النسبة ونوعها والمدة.
class _RateFields extends StatelessWidget {
  const _RateFields({required this.rate, required this.years, required this.type, required this.onType, required this.onChanged});
  final TextEditingController rate;
  final TextEditingController years;
  final RateType type;
  final ValueChanged<RateType> onType;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Row(children: [
        Expanded(
          child: TextField(
            controller: rate,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'نسبة الربح السنوية', suffixText: '%'),
            onChanged: (_) => onChanged(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: years,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'المدة', suffixText: 'سنة'),
            onChanged: (_) => onChanged(),
          ),
        ),
      ]),
      const SizedBox(height: 12),
      SegmentedButton<RateType>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: RateType.flat, label: Text('نسبة ثابتة')),
          ButtonSegment(value: RateType.reducing, label: Text('رصيد متناقص')),
        ],
        selected: {type},
        onSelectionChanged: (s) => onType(s.first),
      ),
    ]);
  }
}

int _months(TextEditingController years) {
  final y = Fmt.parse(years.text) ?? 0;
  return (y * 12).round().clamp(0, 600);
}

class InstallmentTab extends StatefulWidget {
  const InstallmentTab({super.key, required this.store});
  final LocalStore store;

  @override
  State<InstallmentTab> createState() => _InstallmentTabState();
}

class _InstallmentTabState extends State<InstallmentTab> with AutomaticKeepAliveClientMixin {
  late final _amount = TextEditingController(text: widget.store.getString('amount') ?? '100000');
  late final _rate = TextEditingController(text: widget.store.getString('rate') ?? '4.5');
  late final _years = TextEditingController(text: widget.store.getString('years') ?? '5');
  late final _fee = TextEditingController(text: widget.store.getString('fee') ?? '1');
  late RateType _type = widget.store.getBool('reducing') ? RateType.reducing : RateType.flat;

  @override
  bool get wantKeepAlive => true;

  void _changed() {
    widget.store.setString('amount', _amount.text);
    widget.store.setString('rate', _rate.text);
    widget.store.setString('years', _years.text);
    widget.store.setString('fee', _fee.text);
    setState(() {});
  }

  LoanResult get _result => calcLoan(
        Fmt.parse(_amount.text) ?? 0,
        (Fmt.parse(_rate.text) ?? 0) / 100,
        _months(_years),
        _type,
        feeRate: (Fmt.parse(_fee.text) ?? 0) / 100,
        feeCap: 5000,
      );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final r = _result;
    final t = Theme.of(context).textTheme;
    final apr = effectiveAnnualRate(r.principal, r.installment, r.months);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      HeroCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('القسط الشهري', style: t.titleSmall?.copyWith(color: Colors.white70)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(Fmt.money(r.installment),
                style: t.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 6),
          Text('لمدة ${r.months} شهرًا · النسبة الفعلية ${Fmt.number(double.parse((apr * 100).toStringAsFixed(2)))}% سنويًا',
              style: t.bodyMedium?.copyWith(color: Colors.white70)),
        ]),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _amount,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: t.headlineSmall,
        decoration: const InputDecoration(labelText: 'مبلغ التمويل', suffixText: 'ر.س'),
        onChanged: (_) => _changed(),
      ),
      const SizedBox(height: 12),
      _RateFields(
        rate: _rate,
        years: _years,
        type: _type,
        onChanged: _changed,
        onType: (v) {
          widget.store.setBool('reducing', v == RateType.reducing);
          setState(() => _type = v);
        },
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _fee,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'الرسوم الإدارية', suffixText: '%', helperText: 'بحد أعلى 5,000 ر.س'),
        onChanged: (_) => _changed(),
      ),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: StatTile(icon: Icons.trending_up_rounded, label: 'إجمالي الأرباح', value: Fmt.money(r.profit))),
        const SizedBox(width: 10),
        Expanded(child: StatTile(icon: Icons.payments_rounded, label: 'إجمالي السداد', value: Fmt.money(r.totalPaid))),
      ]),
      const SizedBox(height: 10),
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            InfoRow('مبلغ التمويل', Fmt.money(r.principal)),
            InfoRow('الأرباح', Fmt.money(r.profit)),
            InfoRow('الرسوم الإدارية', Fmt.money(r.fee)),
            const Divider(height: 20),
            InfoRow('التكلفة الكاملة', Fmt.money(r.costWithFee), bold: true, color: Brand.greenDark),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.share_rounded),
            label: const Text('مشاركة'),
            onPressed: r.installment <= 0
                ? null
                : () => SharePlus.instance.share(ShareParams(
                      text: 'تمويل ${Fmt.money(r.principal)} لمدة ${r.months} شهرًا\n'
                          'القسط الشهري: ${Fmt.money(r.installment)}\n'
                          'إجمالي الأرباح: ${Fmt.money(r.profit)}\n'
                          'الرسوم: ${Fmt.money(r.fee)}\n'
                          'النسبة الفعلية: ${(apr * 100).toStringAsFixed(2)}%',
                    )),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            icon: const Icon(Icons.table_rows_rounded),
            label: const Text('جدول السداد'),
            onPressed: r.installment <= 0
                ? null
                : () => Navigator.push(context, MaterialPageRoute(builder: (_) => SchedulePage(result: r))),
          ),
        ),
      ]),
      const SizedBox(height: 14),
      Text(
        'البنوك في السعودية تعلن غالبًا "نسبة ثابتة" على أصل المبلغ، والنسبة الفعلية (APR) تكون أعلى منها. قارن بالنسبة الفعلية.',
        style: t.bodySmall?.copyWith(color: Brand.inkSoft),
        textAlign: TextAlign.center,
      ),
    ]);
  }
}

class AffordTab extends StatefulWidget {
  const AffordTab({super.key, required this.store});
  final LocalStore store;

  @override
  State<AffordTab> createState() => _AffordTabState();
}

class _AffordTabState extends State<AffordTab> with AutomaticKeepAliveClientMixin {
  late final _salary = TextEditingController(text: widget.store.getString('salary') ?? '');
  late final _obligations = TextEditingController(text: widget.store.getString('oblig') ?? '0');
  late final _dbr = TextEditingController(text: widget.store.getString('dbr') ?? '33.33');
  late final _rate = TextEditingController(text: widget.store.getString('a_rate') ?? '4.5');
  late final _years = TextEditingController(text: widget.store.getString('a_years') ?? '5');
  RateType _type = RateType.flat;

  @override
  bool get wantKeepAlive => true;

  void _changed() {
    widget.store.setString('salary', _salary.text);
    widget.store.setString('oblig', _obligations.text);
    widget.store.setString('dbr', _dbr.text);
    widget.store.setString('a_rate', _rate.text);
    widget.store.setString('a_years', _years.text);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final t = Theme.of(context).textTheme;
    final salary = Fmt.parse(_salary.text) ?? 0;
    final maxInst = (salary * (Fmt.parse(_dbr.text) ?? 0) / 100 - (Fmt.parse(_obligations.text) ?? 0)).clamp(0, double.infinity).toDouble();
    final months = _months(_years);
    final maxP = maxPrincipal(maxInst, (Fmt.parse(_rate.text) ?? 0) / 100, months, _type);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      HeroCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('أقصى مبلغ تقريبي', style: t.titleSmall?.copyWith(color: Colors.white70)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(Fmt.money(maxP.floorToDouble()),
                style: t.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 6),
          Text('بقسط أقصاه ${Fmt.money(maxInst)} لمدة $months شهرًا',
              style: t.bodyMedium?.copyWith(color: Colors.white70)),
        ]),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _salary,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: t.headlineSmall,
        decoration: const InputDecoration(labelText: 'صافي الراتب الشهري', suffixText: 'ر.س'),
        onChanged: (_) => _changed(),
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
          child: TextField(
            controller: _obligations,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'أقساط حالية', suffixText: 'ر.س'),
            onChanged: (_) => _changed(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: _dbr,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'نسبة الاستقطاع', suffixText: '%'),
            onChanged: (_) => _changed(),
          ),
        ),
      ]),
      const SizedBox(height: 12),
      _RateFields(
        rate: _rate,
        years: _years,
        type: _type,
        onChanged: _changed,
        onType: (v) => setState(() => _type = v),
      ),
      const SizedBox(height: 14),
      Text(
        'نسبة الاستقطاع الشائعة للتمويل الشخصي ثلث الراتب، وتختلف حسب الجهة ونوع التمويل وحجم الراتب.',
        style: t.bodySmall?.copyWith(color: Brand.inkSoft),
        textAlign: TextAlign.center,
      ),
    ]);
  }
}
