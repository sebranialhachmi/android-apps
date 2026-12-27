import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../data/app_data.dart';
import '../data/catalog.dart';
import '../data/extras.dart';
import '../data/models.dart';
import 'ui.dart';

// ———————————————— قائمة المشتريات ————————————————

class ShoppingPage extends StatefulWidget {
  const ShoppingPage({super.key, required this.data});
  final AppData data;

  @override
  State<ShoppingPage> createState() => _ShoppingPageState();
}

class _ShoppingPageState extends State<ShoppingPage> {
  AppData get d => widget.data;
  final _input = TextEditingController();

  List<ShopItem> get _sorted => [...d.shopping.where((i) => !i.done), ...d.shopping.where((i) => i.done)];
  double get _total => d.shopping.fold(0.0, (a, i) => a + i.total);
  double get _boughtTotal => d.shopping.where((i) => i.done).fold(0.0, (a, i) => a + i.total);

  Future<void> _add(String raw) async {
    if (raw.trim().isEmpty) return;
    final (name, qty) = parseQuickItem(raw);
    d.shopping.add(ShopItem(name: name, qty: qty));
    _input.clear();
    await d.save();
  }

  Future<void> _edit(ShopItem it) async {
    final name = TextEditingController(text: it.name);
    final qty = TextEditingController(text: Fmt.number(it.qty));
    final price = TextEditingController(text: it.price > 0 ? Fmt.number(it.price) : '');
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(controller: name, decoration: InputDecoration(labelText: tr('الغرض', 'Item'))),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: qty,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: tr('الكمية', 'Qty')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: AmountField(controller: price, label: tr('سعر الوحدة', 'Unit price'))),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () {
                    d.shopping.remove(it);
                    Navigator.pop(ctx, true);
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(tr('حذف', 'Delete')),
                ),
                const Spacer(),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('حفظ', 'Save'))),
              ],
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    if (d.shopping.contains(it)) {
      it
        ..name = name.text.trim().isEmpty ? it.name : name.text.trim()
        ..qty = Fmt.parse(qty.text) ?? it.qty
        ..price = Fmt.parse(price.text) ?? 0;
    }
    await d.save();
  }

  /// يسجّل ما اشتُري كمصروف ثم يمسحه من القائمة.
  Future<void> _record() async {
    final bought = d.shopping.where((i) => i.done).toList();
    if (bought.isEmpty) return;
    final total = _boughtTotal;
    if (total > 0) {
      final cat = d.categories.any((c) => c.id == 'food') ? 'food' : 'other';
      await d.addTxn(Txn(type: TxnType.expense, amount: total, categoryId: cat, note: tr('مشتريات', 'Groceries')));
    }
    d.shopping.removeWhere((i) => i.done);
    await d.save();
    if (mounted) {
      showSnack(
        context,
        total > 0
            ? tr('سجّلت ${Fmt.money(total)} في مصاريفك', '${Fmt.money(total)} added to your spending')
            : tr('أزلت ما اشتريته من القائمة', 'Bought items cleared'),
      );
    }
  }

  void _share() {
    final b = StringBuffer('🛒 ${tr('قائمة المشتريات', 'Shopping list')}\n');
    for (final i in _sorted) {
      final q = i.qty == 1 ? '' : ' × ${Fmt.number(i.qty)}';
      b.writeln('${i.done ? '✅' : '▫️'} ${i.name}$q');
    }
    SharePlus.instance.share(ShareParams(text: b.toString()));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) {
        final items = _sorted;
        final done = d.shopping.where((i) => i.done).length;
        return Scaffold(
          appBar: GradientAppBarFrame(
            child: AppBar(
              title: Text(tr('قائمة المشتريات', 'Shopping list')),
              actions: [
                if (items.isNotEmpty)
                  IconButton(tooltip: tr('مشاركة', 'Share'), icon: const Icon(Icons.share_rounded), onPressed: _share),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              TextField(
                controller: _input,
                textInputAction: TextInputAction.done,
                onSubmitted: _add,
                decoration: InputDecoration(
                  hintText: tr('أضف غرضًا… مثل: طماطم 2', 'Add an item… e.g. tomatoes 2'),
                  prefixIcon: const Icon(Icons.add_shopping_cart_rounded),
                  suffixIcon: IconButton(icon: const Icon(Icons.add_circle_rounded), onPressed: () => _add(_input.text)),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final s in shopSuggestions.where((s) => !d.shopping.any((i) => i.name == s)).take(8))
                    ActionChip(label: Text(s), onPressed: () => _add(s)),
                ],
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Text(
                    tr('القائمة فارغة. اكتب ما تحتاجه واضغط إضافة.', 'The list is empty. Type what you need and tap add.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Brand.inkSoft),
                  ),
                ),
              for (final it in items)
                Card(
                  child: ListTile(
                    onTap: () => _edit(it),
                    leading: Checkbox(
                      value: it.done,
                      onChanged: (v) async {
                        it.done = v ?? false;
                        await d.save();
                      },
                    ),
                    title: Text(
                      it.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        decoration: it.done ? TextDecoration.lineThrough : null,
                        color: it.done ? Brand.inkSoft : null,
                      ),
                    ),
                    subtitle: it.qty != 1 ? Text('× ${Fmt.number(it.qty)}') : null,
                    trailing: it.price > 0 ? Text(Fmt.money(it.total), style: const TextStyle(fontWeight: FontWeight.w700)) : null,
                  ),
                ),
              if (_total > 0) ...[
                const SizedBox(height: 8),
                Text(
                  tr('المجموع التقريبي: ${Fmt.money(_total)}', 'Estimated total: ${Fmt.money(_total)}'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ],
          ),
          floatingActionButton: done == 0
              ? null
              : FloatingActionButton.extended(
                  onPressed: _record,
                  icon: const Icon(Icons.done_all_rounded),
                  label: Text(
                    _boughtTotal > 0 ? tr('سجّل كمصروف', 'Record as spending') : tr('أزل ما اشتريته', 'Clear bought'),
                  ),
                ),
        );
      },
    );
  }
}

// ———————————————— مفكرتي ————————————————

class NotesPage extends StatefulWidget {
  const NotesPage({super.key, required this.data});
  final AppData data;

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  AppData get d => widget.data;
  String _q = '';

  void _open([Note? n]) => Navigator.push(context, MaterialPageRoute(builder: (_) => NoteEditor(data: d, note: n)));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) {
        final q = _q.trim().toLowerCase();
        final list = d.notes.where((n) => q.isEmpty || n.plain.toLowerCase().contains(q)).toList()
          ..sort((a, b) {
            if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
            return b.updated.compareTo(a.updated);
          });
        return Scaffold(
          appBar: GradientAppBarFrame(child: AppBar(title: Text(tr('مفكرتي', 'My notes')))),
          floatingActionButton: FloatingActionButton(
            tooltip: tr('ملاحظة جديدة', 'New note'),
            onPressed: () => _open(),
            child: const Icon(Icons.edit_rounded),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              if (d.notes.length > 3)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextField(
                    onChanged: (v) => setState(() => _q = v),
                    decoration: InputDecoration(hintText: tr('ابحث في ملاحظاتك', 'Search your notes'), prefixIcon: const Icon(Icons.search_rounded)),
                  ),
                ),
              if (d.notes.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: Text(
                    tr('لا ملاحظات بعد. اضغط القلم لتكتب أول ملاحظة.', 'No notes yet. Tap the pen to write your first one.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Brand.inkSoft),
                  ),
                ),
              for (final n in list)
                Card(
                  color: n.color == 0 ? null : (Brand.isDark ? noteColors[n.color].withValues(alpha: .22) : noteColors[n.color]),
                  child: ListTile(
                    onTap: () => _open(n),
                    title: Text(
                      n.title.trim().isEmpty ? (n.body.trim().split('\n').first) : n.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      n.title.trim().isEmpty ? Fmt.date(n.updated) : n.body.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: n.pinned ? const Icon(Icons.push_pin_rounded, size: 18) : null,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class NoteEditor extends StatefulWidget {
  const NoteEditor({super.key, required this.data, this.note});
  final AppData data;
  final Note? note;

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late final Note n = widget.note ?? Note();
  late final _title = TextEditingController(text: n.title);
  late final _body = TextEditingController(text: n.body);
  bool _deleted = false;

  Future<void> _save() async {
    if (_deleted) return;
    final changed = _title.text != n.title || _body.text != n.body;
    n
      ..title = _title.text
      ..body = _body.text;
    final list = widget.data.notes;
    if (n.isEmpty) {
      list.remove(n);
    } else {
      if (changed) n.updated = DateTime.now();
      if (!list.contains(n)) list.add(n);
    }
    await widget.data.save();
  }

  @override
  void dispose() {
    _save();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = n.color == 0 ? null : (Brand.isDark ? noteColors[n.color].withValues(alpha: .18) : noteColors[n.color]);
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        actions: [
          IconButton(
            tooltip: n.pinned ? tr('إلغاء التثبيت', 'Unpin') : tr('تثبيت', 'Pin'),
            icon: Icon(n.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined),
            onPressed: () => setState(() => n.pinned = !n.pinned),
          ),
          PopupMenuButton<int>(
            icon: const Icon(Icons.palette_outlined),
            tooltip: tr('اللون', 'Colour'),
            onSelected: (i) => setState(() => n.color = i),
            itemBuilder: (_) => [
              for (var i = 0; i < noteColors.length; i++)
                PopupMenuItem(
                  value: i,
                  child: Row(
                    children: [
                      CircleAvatar(radius: 10, backgroundColor: noteColors[i]),
                      if (n.color == i) ...[const SizedBox(width: 8), const Icon(Icons.check_rounded, size: 18)],
                    ],
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: tr('مشاركة', 'Share'),
            icon: const Icon(Icons.share_rounded),
            onPressed: () {
              final t = [_title.text.trim(), _body.text.trim()].where((e) => e.isNotEmpty).join('\n');
              if (t.isNotEmpty) SharePlus.instance.share(ShareParams(text: t));
            },
          ),
          IconButton(
            tooltip: tr('حذف', 'Delete'),
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              _deleted = true;
              widget.data.notes.remove(n);
              await widget.data.save();
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          TextField(
            controller: _title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            decoration: InputDecoration(
              hintText: tr('العنوان', 'Title'),
              border: InputBorder.none,
              filled: false,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
          TextField(
            controller: _body,
            autofocus: widget.note == null,
            maxLines: null,
            minLines: 12,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              hintText: tr('اكتب هنا…', 'Write here…'),
              border: InputBorder.none,
              filled: false,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }
}

// ———————————————— المحفظة ————————————————

class WalletPage extends StatelessWidget {
  const WalletPage({super.key, required this.data});
  final AppData data;

  @override
  Widget build(BuildContext context) {
    final d = data;
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) {
        // مجموع كل عملة على حدة: لا نحوّل بين العملات.
        final totals = <String, double>{};
        for (final a in d.accounts) {
          totals[a.currency] = (totals[a.currency] ?? 0) + a.balance;
        }
        return Scaffold(
          appBar: GradientAppBarFrame(child: AppBar(title: Text(tr('المحفظة', 'Wallet')))),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showAccountSheet(context, d),
            icon: const Icon(Icons.add_card_rounded),
            label: Text(tr('حساب أو بطاقة', 'Account or card')),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              Text(
                tr(
                  'أضف حساباتك البنكية وبطاقاتك ونقودك بأي عملة، مثل حساب باليورو. أرصدتها منفصلة عن رصيدك الرئيسي، ولا نحفظ أي أرقام بطاقات.',
                  'Add your bank accounts, cards and cash in any currency, like a euro account. They are kept apart from your main balance, and no card numbers are stored.',
                ),
                style: TextStyle(color: Brand.inkSoft),
              ),
              const SizedBox(height: 12),
              if (totals.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr('المجموع حسب العملة', 'Total by currency'), style: TextStyle(color: Brand.inkSoft)),
                        const SizedBox(height: 6),
                        for (final e in totals.entries)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              Fmt.money(e.value, currencyOf(e.key).symbol),
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              for (final a in d.accounts)
                Card(
                  child: ListTile(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AccountPage2(data: d, account: a))),
                    leading: ColorBadge(icon: a.kind.icon, color: colorAt(a.color)),
                    title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${a.kind.label} · ${currencyOf(a.currency).name}'),
                    trailing: Text(
                      Fmt.money(a.balance, currencyOf(a.currency).symbol),
                      style: TextStyle(fontWeight: FontWeight.w800, color: a.balance < 0 ? expenseColor : null),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

Future<void> showAccountSheet(BuildContext context, AppData d, {Account? edit}) async {
  final name = TextEditingController(text: edit?.name ?? '');
  final opening = TextEditingController();
  var kind = edit?.kind ?? AccountKind.bank;
  var cur = edit?.currency ?? d.profile.currency;
  var color = edit?.color ?? 1;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(edit == null ? tr('حساب أو بطاقة جديدة', 'New account or card') : tr('تعديل', 'Edit'),
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              GlideSegmentedButton<AccountKind>(
                segments: [for (final k in AccountKind.values) ButtonSegment(value: k, label: Text(k.label), icon: Icon(k.icon))],
                selected: {kind},
                showSelectedIcon: false,
                onSelectionChanged: (s) => set(() => kind = s.first),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: name,
                decoration: InputDecoration(labelText: tr('الاسم، مثل: حسابي باليورو', 'Name, e.g. My euro account')),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: cur,
                isExpanded: true,
                decoration: InputDecoration(labelText: tr('العملة', 'Currency')),
                items: [for (final c in currencies) DropdownMenuItem(value: c.code, child: Text('${c.symbol}  ${c.name}'))],
                onChanged: (v) => set(() => cur = v ?? cur),
              ),
              if (edit == null) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: opening,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: InputDecoration(labelText: tr('الرصيد الحالي', 'Current balance'), suffixText: currencyOf(cur).symbol),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < colorChoices.length; i++)
                    GestureDetector(
                      onTap: () => set(() => color = i),
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: colorChoices[i],
                        child: color == i ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('حفظ', 'Save'))),
            ],
          ),
        ),
      ),
    ),
  );
  if (ok != true || name.text.trim().isEmpty) return;
  if (edit == null) {
    final a = Account(name: name.text.trim(), kind: kind, currency: cur, color: color);
    final v = Fmt.parse(opening.text.replaceAll('−', '-')) ?? 0;
    if (v != 0) a.moves.add(AccountMove(amount: v, note: tr('رصيد البداية', 'Opening balance')));
    d.accounts.add(a);
  } else {
    edit
      ..name = name.text.trim()
      ..kind = kind
      ..currency = cur
      ..color = color;
  }
  await d.save();
}

/// صفحة حساب في المحفظة: الرصيد والإيداعات والسحوبات.
class AccountPage2 extends StatelessWidget {
  const AccountPage2({super.key, required this.data, required this.account});
  final AppData data;
  final Account account;

  Future<void> _move(BuildContext context, bool deposit) async {
    final amount = TextEditingController();
    final note = TextEditingController();
    final sym = currencyOf(account.currency).symbol;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(deposit ? tr('إيداع', 'Deposit') : tr('سحب أو دفع', 'Withdraw or pay'), style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: amount,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              decoration: InputDecoration(labelText: tr('المبلغ', 'Amount'), suffixText: sym),
            ),
            const SizedBox(height: 10),
            TextField(controller: note, decoration: InputDecoration(labelText: tr('ملاحظة (اختياري)', 'Note (optional)'))),
            const SizedBox(height: 14),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('حفظ', 'Save'))),
          ],
        ),
      ),
    );
    final v = Fmt.parse(amount.text) ?? 0;
    if (ok != true || v <= 0) return;
    account.moves.add(AccountMove(amount: deposit ? v : -v, note: note.text.trim()));
    await data.save();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        final sym = currencyOf(account.currency).symbol;
        final moves = account.moves.reversed.toList();
        return Scaffold(
          appBar: GradientAppBarFrame(
            child: AppBar(
              title: Text(account.name),
              actions: [
                IconButton(
                  tooltip: tr('تعديل', 'Edit'),
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () => showAccountSheet(context, data, edit: account),
                ),
                IconButton(
                  tooltip: tr('حذف', 'Delete'),
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () async {
                    final ok = await confirmDialog(
                      context,
                      title: tr('حذف ${account.name}؟', 'Delete ${account.name}?'),
                      message: tr('يُحذف الحساب وسجلّه من المحفظة.', 'The account and its history are removed from the wallet.'),
                      destructive: true,
                      confirmText: tr('احذف', 'Delete'),
                    );
                    if (!ok) return;
                    data.accounts.remove(account);
                    await data.save();
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      ColorBadge(icon: account.kind.icon, color: colorAt(account.color), size: 52),
                      const SizedBox(height: 8),
                      Text('${account.kind.label} · ${currencyOf(account.currency).name}', style: TextStyle(color: Brand.inkSoft)),
                      const SizedBox(height: 4),
                      Text(
                        Fmt.money(account.balance, sym),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _move(context, true),
                      style: FilledButton.styleFrom(backgroundColor: incomeColor),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(tr('إيداع', 'Deposit')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _move(context, false),
                      style: FilledButton.styleFrom(backgroundColor: expenseColor),
                      icon: const Icon(Icons.remove_rounded),
                      label: Text(tr('سحب', 'Withdraw')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final m in moves)
                Card(
                  child: ListTile(
                    title: Text(m.note.isEmpty ? (m.amount >= 0 ? tr('إيداع', 'Deposit') : tr('سحب', 'Withdrawal')) : m.note),
                    subtitle: Text(Fmt.date(m.date)),
                    trailing: Text(
                      '${m.amount >= 0 ? '+' : '−'}${Fmt.money(m.amount.abs(), sym)}',
                      style: TextStyle(fontWeight: FontWeight.w800, color: m.amount >= 0 ? incomeColor : expenseColor),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
