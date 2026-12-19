import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../prayer.dart';
import '../state.dart';
import 'place_page.dart';

class PrayerSettingsPage extends StatelessWidget {
  const PrayerSettingsPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    return Scaffold(
      appBar: AppBar(title: const Text('المدينة والتنبيهات')),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          final t = Theme.of(context).textTheme;
          Widget adjust(String label, int value, void Function(AppState, int) set) => Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(label, style: t.bodyLarge)),
                      IconButton(icon: const Icon(Icons.remove_circle_outline_rounded), onPressed: value <= -10 ? null : () => s.update((x) => set(x, value - 1))),
                      SizedBox(width: 64, child: Text('${value > 0 ? '+' : ''}$value د', textAlign: TextAlign.center, style: t.titleSmall)),
                      IconButton(icon: const Icon(Icons.add_circle_outline_rounded), onPressed: value >= 10 ? null : () => s.update((x) => set(x, value + 1))),
                    ],
                  ),
                ),
              );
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
              Card(child: SwitchListTile(title: const Text('العصر على المذهب الحنفي'), value: s.hanafi, onChanged: (v) => s.update((x) => x.hanafi = v))),
              Card(child: SwitchListTile(title: const Text('نظام 24 ساعة'), value: s.use24h, onChanged: (v) => s.update((x) => x.use24h = v))),
              const SizedBox(height: 12),
              const SectionTitle('تعديل الأوقات'),
              Text('إن اختلفت الأوقات عن تقويم بلدك الرسمي بدقيقة أو دقيقتين، عدّلها هنا.', style: t.bodySmall),
              const SizedBox(height: 8),
              adjust('الفجر', s.fajrAdjust, (x, v) => x.fajrAdjust = v),
              adjust('المغرب', s.maghribAdjust, (x, v) => x.maghribAdjust = v),
              const SizedBox(height: 12),
              const SectionTitle('تنبيه دخول الوقت'),
              Text('قد يتأخر التنبيه دقائق قليلة حسب إعدادات توفير البطارية في هاتفك.', style: t.bodySmall),
              const SizedBox(height: 8),
              for (final id in alertable)
                Card(
                  child: SwitchListTile(
                    title: Text(prayerNames[id]!),
                    value: s.alerts.contains(id),
                    onChanged: (v) async {
                      if (v) await Reminders.instance.requestPermission();
                      s.update((x) => v ? x.alerts.add(id) : x.alerts.remove(id));
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
