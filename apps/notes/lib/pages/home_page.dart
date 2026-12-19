import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../notes.dart';
import 'editor_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.notes});
  final NotesStore notes;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String query = '';
  int opened = 0;

  @override
  void initState() {
    super.initState();
    if (!isRunningTests) widget.notes.syncWidget();
  }

  Future<void> _open(Note n) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => EditorPage(store: widget.notes, note: n)));
    opened++;
    if (opened % 4 == 0) AdsService.instance.showInterstitialAtBreak();
  }

  void _new({bool list = false}) => _open(widget.notes.create(isList: list));

  @override
  Widget build(BuildContext context) {
    final s = widget.notes;
    final t = Theme.of(context).textTheme;
    return AdScaffold(
      appBar: AppBar(title: const Text('مفكرتي'), actions: [SettingsButton(config: appConfig)]),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(heroTag: 'list', tooltip: 'قائمة مهام', onPressed: () => _new(list: true), child: const Icon(Icons.checklist_rounded)),
          const SizedBox(height: 10),
          FloatingActionButton.extended(heroTag: 'note', onPressed: _new, icon: const Icon(Icons.edit_rounded), label: const Text('ملاحظة')),
        ],
      ),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          final list = s.sorted(query: query);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'ابحث في ملاحظاتك'),
                  onChanged: (v) => setState(() => query = v.trim()),
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? EmptyState(
                        icon: Icons.sticky_note_2_rounded,
                        title: query.isEmpty ? 'لا توجد ملاحظات بعد' : 'لا نتائج',
                        subtitle: query.isEmpty ? 'اضغط «ملاحظة» لتكتب أول ملاحظة، أو زر القائمة لقائمة مهام.' : null,
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 120),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: .86),
                        itemCount: list.length,
                        itemBuilder: (context, i) => _NoteCard(note: list[i], onTap: () => _open(list[i]), onToggle: (it) => s.toggleItem(list[i], it), t: t),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note, required this.onTap, required this.onToggle, required this.t});
  final Note note;
  final VoidCallback onTap;
  final ValueChanged<CheckItem> onToggle;
  final TextTheme t;

  @override
  Widget build(BuildContext context) {
    final n = note;
    final items = n.items.where((e) => e.text.trim().isNotEmpty).toList();
    return Material(
      color: noteColors[n.color],
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: n.color == 0 ? Brand.line : Colors.transparent)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(n.title.trim().isEmpty ? (n.isList ? 'قائمة' : 'ملاحظة') : n.title.trim(),
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: Brand.ink)),
                  ),
                  if (n.pinned) Icon(Icons.push_pin_rounded, size: 16, color: Brand.green),
                ],
              ),
              const SizedBox(height: 6),
              Expanded(
                child: n.isList
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final it in items.take(4))
                            InkWell(
                              onTap: () => onToggle(it),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  children: [
                                    Icon(it.done ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, size: 18, color: it.done ? Brand.green : Colors.black45),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(it.text, maxLines: 1, overflow: TextOverflow.ellipsis,
                                          style: t.bodySmall?.copyWith(decoration: it.done ? TextDecoration.lineThrough : null, color: Brand.ink)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (items.length > 4) Text('+${items.length - 4}', style: t.bodySmall),
                        ],
                      )
                    : Text(n.body, maxLines: 7, overflow: TextOverflow.fade, style: t.bodySmall?.copyWith(color: Brand.inkSoft, height: 1.5)),
              ),
              if (n.isList && items.isNotEmpty) Text('${n.doneCount} من ${items.length} منجزة', style: t.labelSmall?.copyWith(color: Brand.greenDark)),
            ],
          ),
        ),
      ),
    );
  }
}
