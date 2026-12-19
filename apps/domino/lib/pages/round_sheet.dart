import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../domino.dart';
import 'tile.dart';

/// إضافة جولة أو تعديلها: من فاز، وكم نقطة (يدويًا أو من الأحجار الباقية).
Future<Round?> showRoundSheet(BuildContext context, Game g, {int? winner, Round? edit, bool roundFive = false}) {
  return showModalBottomSheet<Round>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _RoundSheet(game: g, winner: edit?.winner ?? winner ?? 0, edit: edit, roundFive: roundFive),
  );
}

class _RoundSheet extends StatefulWidget {
  const _RoundSheet({required this.game, required this.winner, this.edit, required this.roundFive});
  final Game game;
  final int winner;
  final Round? edit;
  final bool roundFive;

  @override
  State<_RoundSheet> createState() => _RoundSheetState();
}

class _RoundSheetState extends State<_RoundSheet> {
  late int _winner = widget.winner;
  late final _points = TextEditingController(text: widget.edit == null ? '' : '${widget.edit!.points}');
  late bool _blocked = widget.edit?.blocked ?? false;
  final Set<Tile> _tiles = {};
  bool _picker = false;

  void _setFromTiles() {
    var v = pips(_tiles);
    if (widget.roundFive) v = roundTo5(v);
    _points.text = '$v';
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final g = widget.game;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('من فاز بالجولة؟', style: t.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < g.sides; i++)
              ChoiceChip(label: Text(g.names[i]), selected: _winner == i, onSelected: (_) => setState(() => _winner = i)),
          ]),
          const SizedBox(height: 14),
          TextField(
            controller: _points,
            autofocus: widget.edit == null,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: t.displaySmall?.copyWith(fontWeight: FontWeight.w800),
            decoration: const InputDecoration(labelText: 'النقاط', hintText: '0'),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
            for (final v in [5, 10, 15, 20, 25, 30, 40, 50])
              ActionChip(
                label: Text('+$v'),
                onPressed: () => setState(() => _points.text = '${(int.tryParse(_points.text) ?? 0) + v}'),
              ),
          ]),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: Icon(_picker ? Icons.expand_less_rounded : Icons.grid_view_rounded),
            label: Text(_picker ? 'إخفاء الأحجار' : 'احسب من الأحجار الباقية'),
            onPressed: () => setState(() => _picker = !_picker),
          ),
          if (_picker) ...[
            const SizedBox(height: 10),
            Text('اضغط على الأحجار اللي بقيت مع الخاسرين، ونجمع نقاطها${widget.roundFive ? ' ونقرّبها لأقرب 5' : ''}.',
                style: t.bodySmall, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 10, alignment: WrapAlignment.center, children: [
              for (final tile in allTiles)
                GestureDetector(
                  onTap: () => setState(() {
                    _tiles.contains(tile) ? _tiles.remove(tile) : _tiles.add(tile);
                    _setFromTiles();
                  }),
                  child: DominoTile(a: tile.$1, b: tile.$2, size: 26, selected: _tiles.contains(tile)),
                ),
            ]),
            const SizedBox(height: 8),
            Text('${_tiles.length} أحجار · ${pips(_tiles)} نقطة', textAlign: TextAlign.center, style: t.titleSmall),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _blocked,
            onChanged: (v) => setState(() => _blocked = v),
            title: const Text('قفلة'),
            subtitle: const Text('انتهت الجولة لأن لا أحد يقدر يلعب'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () {
              final p = int.tryParse(Fmt.parse(_points.text)?.round().toString() ?? '') ?? 0;
              if (p <= 0) {
                showSnack(context, 'اكتب النقاط');
                return;
              }
              Navigator.pop(context, Round(winner: _winner, points: p, blocked: _blocked, at: widget.edit?.at));
            },
            child: Text(widget.edit == null ? 'أضف الجولة' : 'حفظ'),
          ),
        ]),
      ),
    );
  }
}
