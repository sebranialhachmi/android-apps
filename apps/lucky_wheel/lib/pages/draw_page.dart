import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../wheel.dart';

class DrawPage extends StatefulWidget {
  const DrawPage({super.key, required this.list});
  final WheelList list;

  @override
  State<DrawPage> createState() => _DrawPageState();
}

class _DrawPageState extends State<DrawPage> {
  final _rnd = math.Random();
  late int _count = widget.list.items.length > 3 ? 3 : 1;
  List<String> _result = [];

  void _draw() => setState(() => _result = drawMany(widget.list.items, _count, _rnd));

  @override
  Widget build(BuildContext context) {
    final max = widget.list.items.length;
    return AdScaffold(
      appBar: AppBar(title: const Text('قرعة بعدة فائزين')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        HeroCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.list.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 4),
            Text('$max أسماء في القائمة', style: const TextStyle(color: Colors.white70)),
          ]),
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              const Expanded(child: Text('عدد الفائزين')),
              IconButton.filledTonal(
                onPressed: _count > 1 ? () => setState(() => _count--) : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text('$_count', style: Theme.of(context).textTheme.titleLarge),
              ),
              IconButton.filledTonal(
                onPressed: _count < max ? () => setState(() => _count++) : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => setState(() => _count = max),
          child: const Text('ترتيب كل الأسماء عشوائيًا'),
        ),
        FilledButton.icon(onPressed: _draw, icon: const Icon(Icons.casino_rounded), label: const Text('اسحب الآن')),
        const SizedBox(height: 16),
        if (_result.isNotEmpty) ...[
          const SectionTitle('النتيجة'),
          const SizedBox(height: 8),
          for (var i = 0; i < _result.length; i++)
            FadeSlideIn(
              key: ValueKey('$i${_result[i]}${_result.hashCode}'),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: i == 0 ? Brand.gold : Brand.mint,
                    foregroundColor: i == 0 ? Colors.white : Brand.greenDark,
                    child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  title: Text(_result[i], style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.share_rounded),
            label: const Text('مشاركة النتيجة'),
            onPressed: () => SharePlus.instance.share(ShareParams(
              text: 'نتيجة القرعة: ${widget.list.name}\n${[for (var i = 0; i < _result.length; i++) '${i + 1}. ${_result[i]}'].join('\n')}',
            )),
          ),
        ],
      ]),
    );
  }
}
