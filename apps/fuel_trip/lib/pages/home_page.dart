import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../config.dart';
import '../fuel.dart';
import 'log_tab.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: AdScaffold(
        appBar: AppBar(
          title: Text(appConfig.appName),
          actions: [SettingsButton(config: appConfig)],
          bottom: const TabBar(tabs: [
            Tab(text: 'تكلفة الرحلة', icon: Icon(Icons.route_rounded)),
            Tab(text: 'سجل التعبئة', icon: Icon(Icons.local_gas_station_rounded)),
          ]),
        ),
        body: TabBarView(children: [TripTab(store: store), LogTab(store: store)]),
      ),
    );
  }
}

class TripTab extends StatefulWidget {
  const TripTab({super.key, required this.store});
  final LocalStore store;

  @override
  State<TripTab> createState() => _TripTabState();
}

class _TripTabState extends State<TripTab> with AutomaticKeepAliveClientMixin {
  final _km = TextEditingController();
  late final _cons = TextEditingController(text: widget.store.getString('cons') ?? '12');
  late bool _kmPerL = widget.store.getBool('kmPerL', fallback: true);
  late int _fuel = widget.store.getInt('fuel');
  late final _price = TextEditingController(text: widget.store.getString('price${widget.store.getInt('fuel')}') ?? Fmt.number(fuels[widget.store.getInt('fuel')].$2));
  bool _round = false;
  int _people = 1;

  @override
  bool get wantKeepAlive => true;

  double get _l100 {
    final v = Fmt.parse(_cons.text) ?? 0;
    return _kmPerL ? l100FromKmPerL(v) : v;
  }

  TripResult get _r => tripCost(
        km: Fmt.parse(_km.text) ?? 0,
        l100: _l100,
        price: Fmt.parse(_price.text) ?? 0,
        roundTrip: _round,
        people: _people,
      );

  void _setFuel(int i) {
    widget.store.setInt('fuel', i);
    setState(() {
      _fuel = i;
      _price.text = widget.store.getString('price$i') ?? Fmt.number(fuels[i].$2);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final r = _r;
    final t = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      HeroCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('تكلفة الوقود', style: t.titleSmall?.copyWith(color: Colors.white70)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(Fmt.money(r.cost), style: t.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 6),
          Text(
            '${Fmt.integer(r.km)} كم · ${Fmt.number(double.parse(r.liters.toStringAsFixed(1)))} لتر'
            '${_people > 1 ? ' · على كل واحد ${Fmt.money(r.perPerson)}' : ''}',
            style: t.bodyMedium?.copyWith(color: Colors.white70),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _km,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: t.headlineSmall,
        decoration: const InputDecoration(labelText: 'المسافة', suffixText: 'كم'),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: 40,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final rt in routes)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: ActionChip(
                label: Text(rt.$1),
                onPressed: () => setState(() => _km.text = Fmt.integer(rt.$2)),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(
          child: TextField(
            controller: _cons,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'استهلاك السيارة', suffixText: _kmPerL ? 'كم/لتر' : 'لتر/100كم'),
            onChanged: (v) {
              widget.store.setString('cons', v);
              setState(() {});
            },
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'تبديل الوحدة',
          icon: const Icon(Icons.swap_horiz_rounded),
          onPressed: () {
            final v = Fmt.parse(_cons.text) ?? 0;
            final converted = v <= 0 ? 0 : 100 / v;
            widget.store.setBool('kmPerL', !_kmPerL);
            setState(() {
              _kmPerL = !_kmPerL;
              _cons.text = converted == 0 ? '' : converted.toStringAsFixed(1);
            });
            widget.store.setString('cons', _cons.text);
          },
        ),
      ]),
      const SizedBox(height: 14),
      Wrap(spacing: 8, children: [
        for (var i = 0; i < fuels.length; i++)
          ChoiceChip(label: Text(fuels[i].$1), selected: _fuel == i, onSelected: (_) => _setFuel(i)),
      ]),
      const SizedBox(height: 10),
      TextField(
        controller: _price,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'سعر اللتر', suffixText: 'ر.س'),
        onChanged: (v) {
          widget.store.setString('price$_fuel', v);
          setState(() {});
        },
      ),
      const SizedBox(height: 12),
      Card(
        margin: EdgeInsets.zero,
        child: Column(children: [
          SwitchListTile(
            value: _round,
            onChanged: (v) => setState(() => _round = v),
            title: const Text('ذهاب وعودة'),
            secondary: const IconBadge(Icons.sync_alt_rounded, size: 38),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const IconBadge(Icons.groups_rounded, size: 38),
            title: const Text('عدد الركاب'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(onPressed: _people > 1 ? () => setState(() => _people--) : null, icon: const Icon(Icons.remove_circle_outline_rounded)),
              Text('$_people', style: t.titleMedium),
              IconButton(onPressed: _people < 20 ? () => setState(() => _people++) : null, icon: const Icon(Icons.add_circle_outline_rounded)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        icon: const Icon(Icons.share_rounded),
        label: const Text('مشاركة التكلفة'),
        onPressed: r.cost <= 0
            ? null
            : () => SharePlus.instance.share(ShareParams(
                  text: 'تكلفة وقود الرحلة: ${Fmt.money(r.cost)}\n'
                      'المسافة: ${Fmt.integer(r.km)} كم${_round ? ' (ذهاب وعودة)' : ''}\n'
                      '${_people > 1 ? 'على كل واحد: ${Fmt.money(r.perPerson)}\n' : ''}'
                      'محسوبة بتطبيق ${appConfig.appName}',
                )),
      ),
    ]);
  }
}
