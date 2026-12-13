import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../games.dart';

/// نافذة إدخال نتيجة جولة لكل الأطراف. ترجع القيم أو null عند الإلغاء.
Future<List<int>?> showRoundSheet(
  BuildContext context, {
  required Match match,
  List<int>? initial,
}) {
  return showModalBottomSheet<List<int>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _RoundSheet(match: match, initial: initial),
  );
}

class _RoundSheet extends StatefulWidget {
  const _RoundSheet({required this.match, this.initial});
  final Match match;
  final List<int>? initial;

  @override
  State<_RoundSheet> createState() => _RoundSheetState();
}

class _RoundSheetState extends State<_RoundSheet> {
  late final List<TextEditingController> _ctrls;
  late final List<bool> _negative;
  late final Set<int> _out = widget.match.eliminated;
  int _focused = 0;

  @override
  void initState() {
    super.initState();
    final n = widget.match.sides;
    final init = widget.initial;
    _ctrls = List.generate(n, (i) {
      final v = init != null && i < init.length ? init[i] : null;
      return TextEditingController(text: v == null || v == 0 ? '' : '${v.abs()}');
    });
    _negative = List.generate(
        n, (i) => init != null && i < init.length && init[i] < 0);
    _focused = List.generate(n, (i) => i).firstWhere((i) => !_out.contains(i),
        orElse: () => 0);
  }

  @override
  void dispose() {
    for (final c in _ctrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _quick(int v) {
    setState(() {
      _negative[_focused] = v < 0;
      _ctrls[_focused].text = '${v.abs()}';
    });
  }

  void _save() {
    final values = <int>[];
    for (var i = 0; i < _ctrls.length; i++) {
      if (_out.contains(i) && widget.initial == null) {
        values.add(0);
        continue;
      }
      final parsed = Fmt.parse(_ctrls[i].text)?.round() ?? 0;
      values.add(_negative[i] ? -parsed : parsed);
    }
    Navigator.pop(context, values);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.match;
    final preset = presetById(m.presetId);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.initial == null ? 'نتيجة الجولة ${m.rounds.length + 1}' : 'تعديل الجولة',
              style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          for (var i = 0; i < m.sides; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(m.names[i],
                        style: theme.textTheme.titleSmall,
                        overflow: TextOverflow.ellipsis),
                  ),
                  IconButton(
                    tooltip: 'موجب أو سالب',
                    onPressed: _out.contains(i) && widget.initial == null
                        ? null
                        : () => setState(() => _negative[i] = !_negative[i]),
                    icon: Icon(_negative[i] ? Icons.remove_circle : Icons.add_circle,
                        color: _negative[i] ? theme.colorScheme.error : theme.colorScheme.primary),
                  ),
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _ctrls[i],
                      enabled: !(_out.contains(i) && widget.initial == null),
                      autofocus: i == _focused,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      onTap: () => setState(() => _focused = i),
                      style: theme.textTheme.titleLarge,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: _out.contains(i) ? 'خرج' : '0',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (preset.quickValues.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('أزرار سريعة لـ ${m.names[_focused]}',
                style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final v in preset.quickValues)
                  ActionChip(
                    label: Text(v > 0 ? '+$v' : '$v', textDirection: TextDirection.ltr),
                    onPressed: () => _quick(v),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: const Text('حفظ الجولة'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          ),
        ],
      ),
    );
  }
}
