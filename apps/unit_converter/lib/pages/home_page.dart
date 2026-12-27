import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config.dart';
import '../units.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late String _cat = widget.store.getString('cat') ?? 'length';
  late String _from;
  late String _to;
  final _input = TextEditingController(text: '1');
  late List<Favorite> _favs = [
    for (final s in (widget.store.getString('favs') ?? '').split(';'))
      if (Favorite.parse(s) != null) Favorite.parse(s)!,
  ];

  Category get cat => categoryOf(_cat);

  @override
  void initState() {
    super.initState();
    _loadPair();
  }

  void _loadPair() {
    const defaults = {
      'length': ('m', 'ft'),
      'weight': ('kg', 'lb'),
      'area': ('m2', 'dunam'),
      'volume': ('l', 'gal_us'),
      'temp': ('c', 'f'),
      'speed': ('kmh', 'mph'),
    };
    final d = defaults[_cat] ?? (cat.units.first.id, cat.units.last.id);
    _from = cat.unit(widget.store.getString('from_$_cat') ?? d.$1).id;
    _to = cat.unit(widget.store.getString('to_$_cat') ?? d.$2).id;
    if (_from == _to) _to = cat.units.firstWhere((u) => u.id != _from).id;
  }

  void _savePair() {
    widget.store.setString('cat', _cat);
    widget.store.setString('from_$_cat', _from);
    widget.store.setString('to_$_cat', _to);
  }

  void _saveFavs() => widget.store.setString('favs', _favs.map((f) => f.key).join(';'));

  double? get _value => Fmt.parse(_input.text.replaceAll('−', '-'));

  bool get _isFav => _favs.any((f) => f.cat == _cat && f.from == _from && f.to == _to);

  void _toggleFav() {
    setState(() {
      if (_isFav) {
        _favs.removeWhere((f) => f.cat == _cat && f.from == _from && f.to == _to);
      } else {
        _favs = [..._favs, Favorite(_cat, _from, _to)];
      }
    });
    _saveFavs();
  }

  void _openFav(Favorite f) {
    setState(() {
      _cat = f.cat;
      _from = f.from;
      _to = f.to;
    });
    _savePair();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final v = _value;
    final result = v == null ? null : convert(cat, v, _from, _to);
    final to = cat.unit(_to), from = cat.unit(_from);
    return AdScaffold(
      appBar: AppBar(title: Text(appConfig.appName), actions: [SettingsButton(config: appConfig)]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final c in categories)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(c.name),
                      selected: c.id == _cat,
                      onSelected: (_) {
                        setState(() {
                          _cat = c.id;
                          _loadPair();
                        });
                        _savePair();
                      },
                    ),
                  ),
              ],
            ),
          ),
          if (_favs.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final f in _favs)
                  ActionChip(
                    avatar: const Icon(Icons.star_rounded, size: 16),
                    label: Text('${categoryOf(f.cat).unit(f.from).symbol} ← ${categoryOf(f.cat).unit(f.to).symbol}'),
                    onPressed: () => _openFav(f),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          HeroCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${v == null ? '' : formatNumber(v)} ${from.name} =', textAlign: TextAlign.center, style: t.titleSmall?.copyWith(color: Colors.white70)),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    result == null ? '--' : formatNumber(result),
                    textDirection: TextDirection.ltr,
                    style: t.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(to.name, textAlign: TextAlign.center, style: t.titleMedium?.copyWith(color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _input,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.numberWithOptions(decimal: true, signed: cat.temperature),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩.,٫\-−]'))],
            style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            decoration: InputDecoration(labelText: 'القيمة', suffixText: from.symbol),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _unitPicker('من', _from, (id) => setState(() => _from = id))),
              IconButton.filledTonal(
                tooltip: 'اعكس',
                icon: const Icon(Icons.swap_horiz_rounded),
                onPressed: () {
                  setState(() {
                    final x = _from;
                    _from = _to;
                    _to = x;
                  });
                  _savePair();
                },
              ),
              Expanded(child: _unitPicker('إلى', _to, (id) => setState(() => _to = id))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _toggleFav,
                  icon: LiquidFillIcon(filled: _isFav, icon: Icons.star_rounded, outlineIcon: Icons.star_border_rounded, size: 20, color: const Color(0xFFF59F00)),
                  label: Text(_isFav ? 'في المفضلة' : 'أضف للمفضلة'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: result == null
                      ? null
                      : () {
                          Clipboard.setData(ClipboardData(text: formatNumber(result)));
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نسخت النتيجة')));
                        },
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('انسخ'),
                ),
              ),
            ],
          ),
          if (v != null) ...[
            const SizedBox(height: 18),
            SectionTitle('${formatNumber(v)} ${from.name} في كل الوحدات'),
            const SizedBox(height: 6),
            Card(
              child: Column(
                children: [
                  for (final u in cat.units.where((u) => u.id != _from))
                    ListTile(
                      dense: true,
                      title: Text(u.name),
                      trailing: Text(
                        '${formatNumber(convert(cat, v, _from, u.id))} ${u.symbol}',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      onTap: () {
                        setState(() => _to = u.id);
                        _savePair();
                      },
                    ),
                ],
              ),
            ),
          ],
          if (_cat == 'area') ...[
            const SizedBox(height: 10),
            Text(
              'الدونم 1000 م² في الأردن وفلسطين وسوريا ولبنان، و2500 م² في العراق. الفدان والقيراط بالمقياس المصري.',
              style: t.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _unitPicker(String label, String value, ValueChanged<String> on) => DropdownButtonFormField<String>(
    key: ValueKey('$_cat-$label-$value'),
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label, isDense: true),
    items: [for (final u in cat.units) DropdownMenuItem(value: u.id, child: Text(u.name, overflow: TextOverflow.ellipsis))],
    onChanged: (id) {
      if (id == null) return;
      on(id);
      _savePair();
    },
  );
}
