import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../config.dart';
import '../hadith.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store, this.today});
  final LocalStore store;
  final DateTime? today;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final int _todayIndex = dayIndex(widget.today ?? DateTime.now());
  late int _i = _todayIndex;
  late final Set<int> _favs = {
    for (final e in widget.store.readList('favs')) (e['i'] as num).toInt(),
  };

  Future<void> _toggleFav(int i) async {
    setState(() => _favs.contains(i) ? _favs.remove(i) : _favs.add(i));
    await widget.store.writeList('favs', [for (final f in _favs) {'i': f}]);
  }

  void _copy(int i) {
    Clipboard.setData(ClipboardData(text: shareText(i)));
    showSnack(context, 'تم النسخ');
  }

  void _go(int delta) => setState(() => _i = (_i + delta) % hadiths.length);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final (text, source) = hadiths[_i];
    final fav = _favs.contains(_i);
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [
          IconButton(
            tooltip: 'كل الأحاديث',
            icon: const Icon(Icons.list_alt_rounded),
            onPressed: () async {
              final picked = await Navigator.push<int>(
                context,
                MaterialPageRoute(builder: (_) => AllPage(favs: _favs, onToggle: _toggleFav)),
              );
              if (picked != null) setState(() => _i = picked);
            },
          ),
          SettingsButton(config: appConfig),
        ],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
        FadeSlideIn(
          key: ValueKey(_i),
          child: HeroCard(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const Icon(Icons.menu_book_rounded, color: Colors.white70, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _i == _todayIndex ? 'حديث اليوم' : 'حديث ${_i + 1} من ${hadiths.length}',
                    style: t.titleSmall?.copyWith(color: Colors.white70),
                  ),
                ),
                if (_i != _todayIndex)
                  TextButton(
                    onPressed: () => setState(() => _i = _todayIndex),
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    child: const Text('اليوم'),
                  ),
              ]),
              const SizedBox(height: 14),
              Text(
                'قال رسول الله ﷺ:',
                style: t.bodyLarge?.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Text(
                '«$text»',
                style: t.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800, height: 1.6),
              ),
              const SizedBox(height: 14),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                  child: Text(source, style: t.bodyMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: _Action(
              icon: fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              iconWidget: LiquidFillIcon(filled: fav, color: const Color(0xFFE03131)),
              label: fav ? 'محفوظ' : 'حفظ',
              onTap: () => _toggleFav(_i),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: _Action(icon: Icons.copy_rounded, label: 'نسخ', onTap: () => _copy(_i))),
          const SizedBox(width: 8),
          Expanded(
            child: _Action(
              icon: Icons.share_rounded,
              label: 'مشاركة',
              onTap: () => SharePlus.instance.share(ShareParams(text: shareText(_i))),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _go(hadiths.length - 1),
              icon: const Icon(Icons.chevron_right_rounded),
              label: const Text('السابق'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _go(1),
              icon: const Icon(Icons.chevron_left_rounded),
              label: const Text('التالي'),
            ),
          ),
        ]),
        const SizedBox(height: 20),
        Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: const IconBadge(Icons.widgets_rounded, size: 42),
            title: const Text('أضف الأداة لشاشتك', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('اضغط مطولًا على الشاشة الرئيسية ← الأدوات (Widgets) ← حديث اليوم.'),
          ),
        ),
        if (_favs.isNotEmpty) ...[
          const SizedBox(height: 20),
          SectionTitle('محفوظاتك (${_favs.length})'),
          const SizedBox(height: 8),
          for (final f in _favs.toList()..sort())
            Card(
              child: ListTile(
                title: Text('«${hadiths[f].$1}»', maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text(hadiths[f].$2),
                onTap: () => setState(() => _i = f),
              ),
            ),
        ],
      ]),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap, this.iconWidget});
  final IconData icon;
  final Widget? iconWidget;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.primaryContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            iconWidget ?? Icon(icon, color: scheme.onPrimaryContainer),
            const SizedBox(height: 4),
            Text(label, maxLines: 1, style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}

class AllPage extends StatefulWidget {
  const AllPage({super.key, required this.favs, required this.onToggle});
  final Set<int> favs;
  final Future<void> Function(int) onToggle;

  @override
  State<AllPage> createState() => _AllPageState();
}

class _AllPageState extends State<AllPage> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final items = [
      for (var i = 0; i < hadiths.length; i++)
        if (_q.isEmpty || hadiths[i].$1.contains(_q)) i,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('كل الأحاديث')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'ابحث بكلمة'),
            onChanged: (v) => setState(() => _q = v.trim()),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? const EmptyState(icon: Icons.search_off_rounded, title: 'لا نتائج')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: items.length,
                  itemBuilder: (_, k) {
                    final i = items[k];
                    return Card(
                      child: ListTile(
                        title: Text('«${hadiths[i].$1}»'),
                        subtitle: Text(hadiths[i].$2),
                        onTap: () => Navigator.pop(context, i),
                        trailing: IconButton(
                          icon: LiquidFillIcon(filled: widget.favs.contains(i)),
                          onPressed: () async {
                            await widget.onToggle(i);
                            setState(() {});
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
