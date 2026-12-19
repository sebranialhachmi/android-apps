import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../content.dart';
import '../history.dart';
import 'result_sheet.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key, required this.history});
  final History history;

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  bool favOnly = false;

  String _when(DateTime d) {
    final n = DateTime.now();
    final hm = '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    if (d.year == n.year && d.month == n.month && d.day == n.day) return 'اليوم $hm';
    return '${d.day}/${d.month}/${d.year} $hm';
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.history;
    return ListenableBuilder(
      listenable: h,
      builder: (context, _) {
        final items = favOnly ? h.items.where((e) => e.fav).toList() : h.items;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
              child: Row(
                children: [
                  FilterChip(label: const Text('المفضلة فقط'), selected: favOnly, onSelected: (v) => setState(() => favOnly = v)),
                  const Spacer(),
                  if (h.items.isNotEmpty)
                    TextButton.icon(
                      onPressed: () async {
                        final ok = await confirmDialog(context, title: 'مسح السجل؟', message: 'نُبقي المفضلة ونمسح الباقي.', destructive: true, confirmText: 'امسح');
                        if (ok) h.clear();
                      },
                      icon: const Icon(Icons.delete_sweep_rounded),
                      label: const Text('مسح'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? EmptyState(icon: Icons.history_rounded, title: favOnly ? 'لا توجد مفضلة بعد' : 'السجل فارغ', subtitle: 'كل ما تمسحه أو تنشئه يظهر هنا.')
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final s = items[i];
                        final c = ScanContent(s.raw);
                        return Dismissible(
                          key: ObjectKey(s),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: AlignmentDirectional.centerEnd,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            color: Colors.red.shade400,
                            child: const Icon(Icons.delete_rounded, color: Colors.white),
                          ),
                          onDismissed: (_) => h.remove(s),
                          child: Card(
                            child: ListTile(
                              leading: IconBadge(kindIcon(c.kind), size: 40),
                              title: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: Text('${s.created ? 'أنشأته' : c.label} · ${_when(s.at)}'),
                              trailing: IconButton(
                                icon: Icon(s.fav ? Icons.star_rounded : Icons.star_outline_rounded, color: s.fav ? const Color(0xFFF59F00) : null),
                                onPressed: () => h.toggleFav(s),
                              ),
                              onTap: () => showResult(context, s.raw, format: s.format),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
