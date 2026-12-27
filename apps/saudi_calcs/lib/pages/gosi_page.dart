import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../calcs.dart';
import 'common.dart';

class GosiPage extends StatefulWidget {
  const GosiPage({super.key});

  @override
  State<GosiPage> createState() => _GosiPageState();
}

class _GosiPageState extends State<GosiPage> {
  final _basic = TextEditingController();
  final _housing = TextEditingController();
  final _other = TextEditingController();
  bool _saudi = true;
  bool _newSystem = false;

  @override
  void dispose() {
    _basic.dispose();
    _housing.dispose();
    _other.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final r = gosi(
      saudi: _saudi,
      basic: readMoney(_basic),
      housing: readMoney(_housing),
      otherAllowances: readMoney(_other),
      registeredOn: _newSystem ? newSystemStart : DateTime(2020),
      at: now,
    );
    void update(String _) => setState(() {});
    return AdScaffold(
      appBar: AppBar(title: const Text('التأمينات وصافي الراتب')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        GlideSegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: true, label: Text('سعودي')),
            ButtonSegment(value: false, label: Text('غير سعودي')),
          ],
          selected: {_saudi},
          onSelectionChanged: (s) => setState(() => _saudi = s.first),
        ),
        if (_saudi)
          CoreSwitchTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('أول تسجيل في التأمينات من 3 يوليو 2024'),
            subtitle: const Text('نظام التأمينات الجديد: نسبة المعاشات ترتفع كل يوليو حتى 2028'),
            value: _newSystem,
            onChanged: (v) => setState(() => _newSystem = v),
          ),
        const SizedBox(height: 8),
        MoneyField(controller: _basic, label: 'الراتب الأساسي', onChanged: update),
        MoneyField(controller: _housing, label: 'بدل السكن', onChanged: update),
        MoneyField(
          controller: _other,
          label: 'بدلات أخرى (اختياري)',
          helper: 'لا تدخل في حساب التأمينات، وتُضاف لصافي الراتب',
          onChanged: update,
        ),
        ResultCard(
          title: 'صافي الراتب بعد خصم التأمينات',
          value: Fmt.money(r.netSalary),
          rows: [
            ('الأجر الخاضع للاشتراك', Fmt.money(r.contributoryWage)),
            ('خصم الموظف (${pct(r.employeeRate)})', Fmt.money(r.employeeShare)),
            ('على صاحب العمل (${pct(r.employerRate)})', Fmt.money(r.employerShare)),
            ('مجموع الاشتراك', Fmt.money(r.totalShare)),
          ],
        ),
        Disclaimer(
          extra: 'الأجر الخاضع = الأساسي + السكن بحد أعلى ${Fmt.money(gosiWageCap)}. '
              'النسب حسب التاريخ الحالي، وتشمل فرع ساند 0.75% على كل طرف للسعودي.',
        ),
      ]),
    );
  }
}
