import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../prayer.dart';
import '../state.dart';
import 'place_page.dart';

class CalcSettingsPage extends StatelessWidget {
  const CalcSettingsPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    return Scaffold(
      appBar: AppBar(title: const Text('المدينة وطريقة الحساب')),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          final t = Theme.of(context).textTheme;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Card(
                child: ListTile(
                  leading: IconBadge(s.place!.gps ? Icons.my_location_rounded : Icons.location_city_rounded),
                  title: Text(s.place!.name),
                  subtitle: const Text('اضغط لتغيير المدينة'),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlacePicker(state: s))),
                ),
              ),
              const SizedBox(height: 12),
              const SectionTitle('طريقة الحساب'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: DropdownButtonFormField<String>(
                    initialValue: s.methodId,
                    isExpanded: true,
                    decoration: const InputDecoration(border: InputBorder.none),
                    items: [for (final m in methods) DropdownMenuItem(value: m.id, child: Text(m.ar))],
                    onChanged: (v) => s.update((x) => x.methodId = v!),
                  ),
                ),
              ),
              Card(
                child: SwitchListTile(
                  title: const Text('العصر على المذهب الحنفي'),
                  value: s.hanafi,
                  onChanged: (v) => s.update((x) => x.hanafi = v),
                ),
              ),
              Card(
                child: SwitchListTile(
                  title: const Text('نظام 24 ساعة'),
                  value: s.use24h,
                  onChanged: (v) => s.update((x) => x.use24h = v),
                ),
              ),
              const SizedBox(height: 12),
              const SectionTitle('تعديل الأوقات'),
              Text('إن اختلفت الأوقات عن الإمساكية الرسمية في بلدك بدقيقة أو دقيقتين، عدّلها هنا.', style: t.bodySmall),
              const SizedBox(height: 8),
              _Stepper(label: 'الإمساك قبل الفجر', value: s.imsakMinutes, unit: 'دقيقة', min: 0, max: 30, step: 5, onChanged: (v) => s.update((x) => x.imsakMinutes = v)),
              _Stepper(label: 'تعديل الفجر', value: s.fajrAdjust, unit: 'دقيقة', min: -10, max: 10, signed: true, onChanged: (v) => s.update((x) => x.fajrAdjust = v)),
              _Stepper(label: 'تعديل المغرب (الإفطار)', value: s.maghribAdjust, unit: 'دقيقة', min: -10, max: 10, signed: true, onChanged: (v) => s.update((x) => x.maghribAdjust = v)),
              _Stepper(
                label: 'بداية رمضان',
                value: s.startShift,
                unit: 'يوم',
                min: -1,
                max: 1,
                signed: true,
                note: 'حسب أم القرى: ${dateAr(s.ramadanStart.subtract(Duration(days: s.startShift)))}. الآن: ${dateAr(s.ramadanStart)}',
                onChanged: (v) => s.update((x) => x.startShift = v),
              ),
              const SizedBox(height: 12),
              const SectionTitle('التنبيهات'),
              Text('تنبيهات تقريبية قد تتأخر دقائق قليلة حسب هاتفك، فلا تعتمد عليها وحدها للإمساك.', style: t.bodySmall),
              const SizedBox(height: 8),
              Card(
                child: SwitchListTile(
                  title: const Text('تنبيه السحور'),
                  subtitle: Text('قبل الإمساك بـ ${s.suhoorMinutes} دقيقة'),
                  value: s.suhoorReminder,
                  onChanged: (v) async {
                    if (v) await Reminders.instance.requestPermission();
                    s.update((x) => x.suhoorReminder = v);
                  },
                ),
              ),
              if (s.suhoorReminder)
                _Stepper(label: 'قبل الإمساك بـ', value: s.suhoorMinutes, unit: 'دقيقة', min: 15, max: 90, step: 15, onChanged: (v) => s.update((x) => x.suhoorMinutes = v)),
              Card(
                child: SwitchListTile(
                  title: const Text('تنبيه قرب الإفطار'),
                  subtitle: Text('قبل المغرب بـ ${s.iftarMinutes} دقائق'),
                  value: s.iftarReminder,
                  onChanged: (v) async {
                    if (v) await Reminders.instance.requestPermission();
                    s.update((x) => x.iftarReminder = v);
                  },
                ),
              ),
              if (s.iftarReminder)
                _Stepper(label: 'قبل المغرب بـ', value: s.iftarMinutes, unit: 'دقيقة', min: 5, max: 30, step: 5, onChanged: (v) => s.update((x) => x.iftarMinutes = v)),
            ],
          );
        },
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.unit,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.signed = false,
    this.note,
  });
  final String label;
  final int value;
  final String unit;
  final int min;
  final int max;
  final int step;
  final bool signed;
  final String? note;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final shown = signed && value > 0 ? '+$value' : '$value';
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(label, style: t.bodyLarge)),
                IconButton(icon: const Icon(Icons.remove_circle_outline_rounded), onPressed: value - step < min ? null : () => onChanged(value - step)),
                SizedBox(width: 70, child: Text('$shown $unit', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: t.titleSmall)),
                IconButton(icon: const Icon(Icons.add_circle_outline_rounded), onPressed: value + step > max ? null : () => onChanged(value + step)),
              ],
            ),
            if (note != null) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(note!, style: t.bodySmall)),
          ],
        ),
      ),
    );
  }
}
