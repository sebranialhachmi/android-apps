import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../state.dart';

class KhatmaTab extends StatelessWidget {
  const KhatmaTab({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final t = Theme.of(context).textTheme;
    final done = s.juzDone;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        HeroCard(
          color: const Color(0xFF263B9E),
          child: Row(
            children: [
              SizedBox(
                width: 76,
                height: 76,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(value: done / 30, strokeWidth: 8, backgroundColor: Colors.white24, color: lanternGold),
                    Center(child: Text('$done/30', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18))),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(done == 30 ? 'ختمت القرآن، تقبّل الله' : 'ختمة رمضان', style: t.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(done == 30 ? 'ابدأ ختمة جديدة متى شئت.' : 'جزء في اليوم يختم القرآن في الشهر. اضغط على الجزء عندما تُتمّه.',
                        style: const TextStyle(fontSize: 13)),
                    if (s.khatmas > 0) ...[
                      const SizedBox(height: 4),
                      Text('الختمات المكتملة: ${s.khatmas}', style: const TextStyle(color: lanternGold, fontWeight: FontWeight.w700)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 5,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: [
            for (var i = 0; i < 30; i++)
              Material(
                color: s.juz[i] ? Brand.green : Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => s.toggleJuz(i),
                  child: Container(
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: s.juz[i] ? Brand.green : Brand.line)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (s.juz[i]) const Icon(Icons.check_rounded, color: Colors.white, size: 18),
                        Text('${i + 1}', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: s.juz[i] ? Colors.white : Brand.ink)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: done == 0
              ? null
              : () async {
                  final ok = await confirmDialog(context,
                      title: done == 30 ? 'ابدأ ختمة جديدة؟' : 'ابدأ من جديد؟',
                      message: done == 30 ? 'نحفظ هذه الختمة في عدد ختماتك.' : 'سيُمسح تقدّمك في هذه الختمة.');
                  if (ok) s.newKhatma();
                },
          icon: const Icon(Icons.refresh_rounded),
          label: Text(done == 30 ? 'ختمة جديدة' : 'ابدأ من جديد'),
        ),
      ],
    );
  }
}
