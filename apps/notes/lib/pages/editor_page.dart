import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../notes.dart';

class EditorPage extends StatefulWidget {
  const EditorPage({super.key, required this.store, required this.note});
  final NotesStore store;
  final Note note;

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  late final Note n = widget.note;
  late final title = TextEditingController(text: n.title);
  late final body = TextEditingController(text: n.body);
  bool deleted = false;

  void _commit() {
    if (deleted) return;
    n.title = title.text;
    n.body = body.text;
    widget.store.upsert(n);
  }

  @override
  void dispose() {
    _commit();
    title.dispose();
    body.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      if (n.isList) {
        body.text = n.items.where((e) => e.text.trim().isNotEmpty).map((e) => e.text).join('\n');
        n.items = [];
      } else {
        n.items = body.text.split('\n').where((l) => l.trim().isNotEmpty).map((l) => CheckItem(l.trim())).toList();
        if (n.items.isEmpty) n.items.add(CheckItem(''));
        body.clear();
      }
      n.isList = !n.isList;
    });
  }

  Future<void> _delete() async {
    final ok = await confirmDialog(context, title: 'احذف الملاحظة؟', destructive: true, confirmText: 'احذف');
    if (!ok || !mounted) return;
    deleted = true;
    final copy = Note.fromJson(n.toJson());
    widget.store.remove(n);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(content: const Text('حُذفت الملاحظة'), action: SnackBarAction(label: 'تراجع', onPressed: () => widget.store.restore(copy))));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: noteColors[n.color],
      appBar: AppBar(
        backgroundColor: noteColors[n.color],
        foregroundColor: Brand.ink,
        actions: [
          IconButton(
            tooltip: n.pinned ? 'إلغاء التثبيت' : 'ثبّت في الأعلى',
            icon: Icon(n.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined),
            onPressed: () => setState(() => n.pinned = !n.pinned),
          ),
          IconButton(tooltip: n.isList ? 'حوّلها إلى نص' : 'حوّلها إلى قائمة', icon: Icon(n.isList ? Icons.notes_rounded : Icons.checklist_rounded), onPressed: _toggleMode),
          IconButton(
            tooltip: 'مشاركة',
            icon: const Icon(Icons.share_rounded),
            onPressed: () {
              n.title = title.text;
              n.body = body.text;
              if (n.plain.isNotEmpty) SharePlus.instance.share(ShareParams(text: n.plain));
            },
          ),
          IconButton(tooltip: 'حذف', icon: const Icon(Icons.delete_outline_rounded), onPressed: _delete),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                children: [
                  TextField(
                    controller: title,
                    style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: Brand.ink),
                    decoration: const InputDecoration(hintText: 'العنوان', border: InputBorder.none, filled: false),
                  ),
                  if (!n.isList)
                    TextField(
                      controller: body,
                      autofocus: n.isEmpty,
                      maxLines: null,
                      minLines: 12,
                      keyboardType: TextInputType.multiline,
                      style: t.bodyLarge?.copyWith(height: 1.7, color: Brand.ink),
                      decoration: const InputDecoration(hintText: 'اكتب ملاحظتك…', border: InputBorder.none, filled: false),
                    )
                  else ...[
                    for (var i = 0; i < n.items.length; i++)
                      Row(
                        key: ObjectKey(n.items[i]),
                        children: [
                          Checkbox(value: n.items[i].done, onChanged: (v) => setState(() => n.items[i].done = v ?? false)),
                          Expanded(
                            child: TextFormField(
                              initialValue: n.items[i].text,
                              autofocus: n.items[i].text.isEmpty && i == n.items.length - 1,
                              style: t.bodyLarge?.copyWith(
                                color: Brand.ink,
                                decoration: n.items[i].done ? TextDecoration.lineThrough : null,
                              ),
                              decoration: const InputDecoration(hintText: 'عنصر', border: InputBorder.none, filled: false, isDense: true),
                              onChanged: (v) => n.items[i].text = v,
                              onFieldSubmitted: (_) => setState(() => n.items.insert(i + 1, CheckItem(''))),
                            ),
                          ),
                          IconButton(icon: const Icon(Icons.close_rounded, size: 18), onPressed: () => setState(() => n.items.removeAt(i))),
                        ],
                      ),
                    TextButton.icon(
                      onPressed: () => setState(() => n.items.add(CheckItem(''))),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('أضف عنصرًا'),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (var i = 0; i < noteColors.length; i++)
                    GestureDetector(
                      onTap: () => setState(() => n.color = i),
                      child: Container(
                        width: 34,
                        height: 34,
                        margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                        decoration: BoxDecoration(
                          color: noteColors[i],
                          shape: BoxShape.circle,
                          border: Border.all(color: n.color == i ? Brand.green : Colors.black26, width: n.color == i ? 3 : 1),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
