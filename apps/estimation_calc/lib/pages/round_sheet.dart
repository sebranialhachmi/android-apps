import 'package:flutter/material.dart';

import '../scoring.dart';

Future<List<Bid>?> showRoundSheet(BuildContext context, {required List<String> players, List<Bid>? initial}) =>
    showModalBottomSheet<List<Bid>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _RoundSheet(players: players, initial: initial),
    );

class _RoundSheet extends StatefulWidget {
  const _RoundSheet({required this.players, this.initial});
  final List<String> players;
  final List<Bid>? initial;

  @override
  State<_RoundSheet> createState() => _RoundSheetState();
}

class _RoundSheetState extends State<_RoundSheet> {
  late final List<Bid> _bids =
      widget.initial?.map((b) => b.copy()).toList() ?? List.generate(widget.players.length, (_) => Bid());
  String? _error;

  int get _bidSum => _bids.fold(0, (s, b) => s + (b.dash ? 0 : b.bid));
  int get _trickSum => _bids.fold(0, (s, b) => s + b.tricks);

  void _setCall(int i, bool v) => setState(() {
        for (final b in _bids) {
          b.call = false;
        }
        _bids[i].call = v;
        if (v) _bids[i].withCall = false;
      });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(children: [
            Expanded(child: Text('جولة جديدة', style: Theme.of(context).textTheme.titleLarge)),
            Chip(label: Text('الطلبات $_bidSum ${_bidSum > 13 ? '(أوفر)' : '(أندر)'}')),
            const SizedBox(width: 4),
            Chip(
              label: Text('الأكلات $_trickSum/13'),
              backgroundColor: _trickSum == 13 ? null : scheme.errorContainer,
            ),
          ]),
        ),
        Flexible(
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
            for (var i = 0; i < _bids.length; i++) _playerCard(i),
          ]),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(_error!, style: TextStyle(color: scheme.error)),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                final err = validateRound(_bids);
                if (err != null) {
                  setState(() => _error = err);
                  return;
                }
                Navigator.pop(context, _bids);
              },
              child: const Text('حفظ الجولة'),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _playerCard(int i) {
    final b = _bids[i];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.players[i], style: const TextStyle(fontWeight: FontWeight.bold)),
          Row(children: [
            Expanded(
              child: _Stepper(
                label: 'الطلب',
                value: b.dash ? 0 : b.bid,
                enabled: !b.dash,
                onChanged: (v) => setState(() => b.bid = v),
              ),
            ),
            Expanded(
              child: _Stepper(label: 'أكل', value: b.tricks, onChanged: (v) => setState(() => b.tricks = v)),
            ),
          ]),
          Wrap(spacing: 6, children: [
            FilterChip(label: const Text('كول'), selected: b.call, onSelected: (v) => _setCall(i, v)),
            FilterChip(
              label: const Text('ويذ'),
              selected: b.withCall,
              onSelected: b.call ? null : (v) => setState(() => b.withCall = v),
            ),
            FilterChip(
              label: const Text('داش'),
              selected: b.dash,
              onSelected: (v) => setState(() {
                b.dash = v;
                if (v) {
                  b.bid = 0;
                  b.call = false;
                  b.withCall = false;
                }
              }),
            ),
            FilterChip(label: const Text('ريسك'), selected: b.risk, onSelected: (v) => setState(() => b.risk = v)),
          ]),
        ]),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.label, required this.value, required this.onChanged, this.enabled = true});
  final String label;
  final int value;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Text(label),
        IconButton(
          tooltip: 'إنقاص $label',
          onPressed: enabled && value > 0 ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text('$value', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        IconButton(
          tooltip: 'زيادة $label',
          onPressed: enabled && value < 13 ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ]);
}
