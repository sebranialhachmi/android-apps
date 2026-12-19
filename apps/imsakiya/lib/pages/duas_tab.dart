import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../duas.dart';

class DuasTab extends StatelessWidget {
  const DuasTab({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: duas.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final d = duas[i];
        return FadeSlideIn(
          delay: Duration(milliseconds: 40 * i),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.title, style: t.titleSmall?.copyWith(color: Brand.green, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('«${d.text}»', style: t.titleMedium?.copyWith(height: 1.7)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(child: Text(d.source, style: t.bodySmall)),
                      IconButton(
                        tooltip: 'نسخ',
                        icon: const Icon(Icons.copy_rounded, size: 20),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: '${d.text}\n(${d.source})'));
                          showSnack(context, 'نُسخ');
                        },
                      ),
                      IconButton(
                        tooltip: 'مشاركة',
                        icon: const Icon(Icons.share_rounded, size: 20),
                        onPressed: () => SharePlus.instance.share(ShareParams(text: '${d.text}\n(${d.source})')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
