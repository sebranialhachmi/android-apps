import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../wheel.dart';

class EditListPage extends StatefulWidget {
  const EditListPage({super.key, this.initial});
  final WheelList? initial;

  @override
  State<EditListPage> createState() => _EditListPageState();
}

class _EditListPageState extends State<EditListPage> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final _items = TextEditingController(text: widget.initial?.items.join('\n') ?? '');

  List<String> get _parsed =>
      _items.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  void _save() {
    final name = _name.text.trim().isEmpty ? 'قائمتي' : _name.text.trim();
    final items = _parsed;
    if (items.length < 2) {
      showSnack(context, 'اكتب خيارين على الأقل، كل خيار في سطر');
      return;
    }
    Navigator.pop(context, WheelList(id: widget.initial?.id ?? newId(), name: name, items: items));
  }

  @override
  Widget build(BuildContext context) {
    return AdScaffold(
      showBanner: false,
      appBar: AppBar(
        title: Text(widget.initial == null ? 'قائمة جديدة' : 'تعديل القائمة'),
        actions: [
          if (widget.initial != null)
            IconButton(
              tooltip: 'حذف القائمة',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                if (await confirmDialog(context, title: 'حذف هذه القائمة؟', destructive: true, confirmText: 'حذف') &&
                    context.mounted) {
                  Navigator.pop(context, WheelList(id: widget.initial!.id, name: '', items: []));
                }
              },
            ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _name, decoration: const InputDecoration(labelText: 'اسم القائمة', hintText: 'مثلًا: مين يغسل الصحون؟')),
        const SizedBox(height: 14),
        TextField(
          controller: _items,
          minLines: 8,
          maxLines: 16,
          decoration: const InputDecoration(labelText: 'الخيارات', hintText: 'كل اسم أو خيار في سطر', alignLabelWithHint: true),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Text('${_parsed.length} خيارات', style: const TextStyle(color: Brand.inkSoft)),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _save, icon: const Icon(Icons.check_rounded), label: const Text('حفظ')),
      ]),
    );
  }
}
