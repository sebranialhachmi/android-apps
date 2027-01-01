import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

import 'catalog.dart';
import 'debts.dart';
import 'extras.dart';
import 'models.dart';
import 'split.dart';
import 'subs.dart';
import 'tasks.dart';

/// كل بيانات كنّاش في مكان واحد، تُحفظ على الجهاز بعد كل تغيير.
class AppData extends ChangeNotifier {
  AppData(this._s) {
    _load();
  }

  final LocalStore _s;

  LocalStore get store => _s;

  /// تفضيلات الإشعارات (كلها مفعّلة افتراضيًا).
  bool get notifMonthly => _s.getBool('notif_monthly', fallback: true);
  bool get notifDebts => _s.getBool('notif_debts', fallback: true);
  bool get notifSubs => _s.getBool('notif_subs', fallback: true);

  Future<void> setNotif(String key, bool v) async {
    await _s.setBool(key, v);
    await syncMoneyReminders();
    notifyListeners();
  }

  late Profile profile;
  late bool isSetUp;
  late List<TxnCategory> categories;
  late List<Txn> txns;
  late List<Pot> pots;
  late Ledger ledger;
  late List<Subscription> subs;
  late List<Group> groups;
  late List<ShopItem> shopping;
  late List<Note> notes;
  late List<Account> accounts;
  late List<Installment> installments;
  late List<TaskItem> tasks;

  List<T> _list<T>(String key, T Function(Map<String, dynamic>) f) {
    final out = <T>[];
    for (final j in _s.readList(key)) {
      try {
        out.add(f(j));
      } catch (_) {}
    }
    return out;
  }

  void _load() {
    profile = Profile.fromJson(_s.readMap('profile') ?? const {});
    isSetUp = _s.getBool('setup_done');
    categories = _list('categories', TxnCategory.fromJson);
    if (categories.isEmpty) categories = TxnCategory.defaults();
    txns = _list('txns', Txn.fromJson);
    pots = _list('pots', Pot.fromJson);
    ledger = Ledger(people: _list('people', Person.fromJson), entries: _list('debt_entries', DebtEntry.fromJson));
    subs = _list('subs', Subscription.fromJson);
    groups = _list('groups', Group.fromJson);
    shopping = _list('shopping', ShopItem.fromJson);
    notes = _list('notes', Note.fromJson);
    accounts = _list('accounts', Account.fromJson);
    installments = _list('installments', Installment.fromJson);
    tasks = _list('tasks', TaskItem.fromJson);
    applyPrefs();
  }

  /// يطبّق اللغة والعملة على الواجهة كلها.
  void applyPrefs() {
    CoreLang.code.value = profile.language;
    Fmt.currency = currencyOf(profile.currency).symbol;
  }

  /// يُستدعى بعد كل حفظ (للمزامنة مع الحساب).
  VoidCallback? onSaved;

  /// هل في الهاتف بيانات فعلية (غير الإعدادات)؟
  bool get hasRecords => txns.isNotEmpty || pots.isNotEmpty || ledger.people.isNotEmpty || subs.isNotEmpty || groups.isNotEmpty || shopping.isNotEmpty || notes.isNotEmpty || accounts.isNotEmpty || installments.isNotEmpty || tasks.isNotEmpty;

  Future<void> save() async {
    notifyListeners();
    onSaved?.call();
    await Future.wait([
      _s.writeMap('profile', profile.toJson()),
      _s.setBool('setup_done', isSetUp),
      _s.writeList('categories', categories.map((e) => e.toJson()).toList()),
      _s.writeList('txns', txns.map((e) => e.toJson()).toList()),
      _s.writeList('pots', pots.map((e) => e.toJson()).toList()),
      _s.writeList('people', ledger.people.map((e) => e.toJson()).toList()),
      _s.writeList('debt_entries', ledger.entries.map((e) => e.toJson()).toList()),
      _s.writeList('subs', subs.map((e) => e.toJson()).toList()),
      _s.writeList('groups', groups.map((e) => e.toJson()).toList()),
      _s.writeList('shopping', shopping.map((e) => e.toJson()).toList()),
      _s.writeList('notes', notes.map((e) => e.toJson()).toList()),
      _s.writeList('accounts', accounts.map((e) => e.toJson()).toList()),
      _s.writeList('installments', installments.map((e) => e.toJson()).toList()),
      _s.writeList('tasks', tasks.map((e) => e.toJson()).toList()),
    ]);
    await syncInstallmentReminders();
    await syncTaskReminders();
    await syncMoneyReminders();
  }

  /// تذكيرات المال: دفعات الديون، ملخص الديون، التقرير الشهري، وتجديد الاشتراكات.
  /// تُحسب الأرقام عند آخر حفظ، وتُعاد جدولتها كلما تغيّر شيء أو فُتح التطبيق.
  Future<void> syncMoneyReminders() async {
    if (kIsWeb || testMode) return;
    try {
      for (final m in _s.readList('money_reminders')) {
        await Reminders.instance.cancel((m['id'] as num).toInt());
      }
      final ids = <Map<String, dynamic>>[];
      for (final r in moneyReminders(DateTime.now())) {
        await Reminders.instance.schedule(id: r.id, title: r.title, body: r.body, at: r.at);
        ids.add({'id': r.id});
      }
      await _s.writeList('money_reminders', ids);
    } catch (_) {
      // التذكير إضافة، ولا يوقف الحفظ.
    }
  }

  /// قائمة تذكيرات المال القادمة (بلا جدولة، لتسهل تجربتها).
  List<PlannedReminder> moneyReminders(DateTime now) {
    final out = <PlannedReminder>[];
    void add(String key, String title, String body, DateTime at) {
      if (at.isAfter(now)) out.add(PlannedReminder(Reminders.idFor('money-$key'), title, body, at));
    }

    // 1) دفعات الديون: لكل شخص له خطة، في يومها الساعة 10 صباحًا، لثلاثة أشهر.
    for (final p in ledger.people.where((p) => p.hasPlan && p.planRemind)) {
      final b = ledger.balanceOf(p.id);
      if (b.abs() < 0.005) continue;
      final parts = planSchedule(b, p.planAmount, max: 3);
      var k = 0;
      var paid = 0.0;
      for (final amt in parts) {
        paid += amt;
        var at = DateTime(now.year, now.month + k, p.planDay, 10);
        if (k == 0 && (!at.isAfter(now) || ledger.paidThisMonth(p, now))) {
          k++;
          at = DateTime(now.year, now.month + k, p.planDay, 10);
        }
        final leftAfter = b.abs() - paid;
        final title = b > 0
            ? tr('دفعة ${p.name}: اطلب منه ${Fmt.money(amt)}', '${p.name} instalment: ask for ${Fmt.money(amt)}')
            : tr('دفعة ${p.name}: أرسل له ${Fmt.money(amt)}', '${p.name} instalment: send ${Fmt.money(amt)}');
        final body = b > 0
            ? tr('بقي له عندك ${Fmt.money(b.abs())} حتى الآن. سجّل ما تستلمه في كنّاش${leftAfter > 0.005 ? '، فيبقى ${Fmt.money(leftAfter)}' : ' ويُقفل الحساب'}.',
                '${Fmt.money(b.abs())} still owed to you. Record what you receive in Kunnash.')
            : tr('بقي عليك له ${Fmt.money(b.abs())} حتى الآن. سجّل ما ترسله في كنّاش${leftAfter > 0.005 ? '، فيبقى ${Fmt.money(leftAfter)}' : ' ويُقفل الحساب'}.',
                'You still owe ${Fmt.money(b.abs())}. Record what you send in Kunnash.');
        add('plan-${p.id}-${at.year}-${at.month}', title, body, at);
        k++;
      }
    }

    // 2) ملخص الديون يوم 15 من كل شهر: كم لك وكم عليك، وأكبر مبلغ مع كل شخص.
    if (notifDebts) {
      final open = ledger.people.where((p) => ledger.balanceOf(p.id).abs() > 0.005).toList()
        ..sort((a, b) => ledger.balanceOf(b.id).abs().compareTo(ledger.balanceOf(a.id).abs()));
      if (open.isNotEmpty) {
        final top = open.take(3).map((p) {
          final b = ledger.balanceOf(p.id);
          return b > 0 ? tr('${p.name} عليه ${Fmt.money(b)}', '${p.name} owes ${Fmt.money(b)}') : tr('لـ${p.name} ${Fmt.money(-b)}', 'you owe ${p.name} ${Fmt.money(-b)}');
        }).join(tr('، ', ', '));
        final title = tr('ديونك: لك ${Fmt.money(ledger.totalToReceive)} وعليك ${Fmt.money(ledger.totalToPay)}',
            'Debts: owed to you ${Fmt.money(ledger.totalToReceive)}, you owe ${Fmt.money(ledger.totalToPay)}');
        for (var k = 0; k < 2; k++) {
          final at = DateTime(now.year, now.month + k, 15, 11);
          add('debts-${at.year}-${at.month}', title, top, at);
        }
      }
    }

    // 3) التقرير الشهري: أول الشهر القادم، بما صرفت ودخل هذا الشهر وما بقي لك.
    if (notifMonthly && txns.isNotEmpty) {
      final at = DateTime(now.year, now.month + 1, 1, 10);
      final spent = spentIn(now), income = incomeIn(now);
      final top = spendingByCategory(now);
      final topText = top.isEmpty ? '' : tr(' أكثر ما صرفت عليه: ${top.first.$1.name} (${Fmt.money(top.first.$2)}).', ' Top: ${top.first.$1.name} (${Fmt.money(top.first.$2)}).');
      add(
        'report-${at.year}-${at.month}',
        tr('تقريرك الشهري في كنّاش', 'Your monthly report'),
        tr('صرفت الشهر الماضي ${Fmt.money(spent)} ودخل ${Fmt.money(income)}. بقي في رصيدك ${Fmt.money(balance)}.$topText',
            'Last month you spent ${Fmt.money(spent)} and earned ${Fmt.money(income)}. Balance: ${Fmt.money(balance)}.$topText'),
        at,
      );
      // وفي منتصف الشهر: كم صرفت حتى الآن.
      final mid = DateTime(now.year, now.month, 20, 20);
      add(
        'mid-${mid.year}-${mid.month}',
        tr('صرفت هذا الشهر ${Fmt.money(spent)} حتى الآن', 'Spent ${Fmt.money(spent)} so far this month'),
        tr('بقي في رصيدك ${Fmt.money(balance)} وما زال في الشهر ${DateTime(now.year, now.month + 1, 0).day - 20} أيام.',
            'Balance ${Fmt.money(balance)} with ${DateTime(now.year, now.month + 1, 0).day - 20} days left.'),
        mid,
      );
    }

    // 4) الاشتراكات: قبل التجديد بالأيام التي اختارها المستخدم، لتجديدين قادمين.
    if (notifSubs) {
      for (final sub in subs.where((x) => !x.paused)) {
        var from = now;
        for (var k = 0; k < 2; k++) {
          final r = sub.nextRenewal(from);
          final before = sub.remindDaysBefore.clamp(0, 30);
          final at = DateTime(r.year, r.month, r.day - before, 10);
          add(
            'sub-${sub.id}-${r.year}-${r.month}-${r.day}',
            before == 0 ? tr('يتجدد ${sub.name} اليوم', '${sub.name} renews today') : tr('يتجدد ${sub.name} بعد $before ${before == 1 ? 'يوم' : 'أيام'}', '${sub.name} renews in $before days'),
            tr('المبلغ ${Fmt.money(sub.amount)}. ألغِه قبل الموعد إن لم تعد تحتاجه.', 'Amount ${Fmt.money(sub.amount)}. Cancel before then if you no longer need it.'),
            at,
          );
          from = DateTime(r.year, r.month, r.day + 1);
        }
      }
    }
    out.sort((a, b) => a.at.compareTo(b.at));
    return out.take(150).toList();
  }

  /// تذكير شهري بكل قسط في يومه الساعة 10 صباحًا، للأشهر الثلاثة القادمة.
  Future<void> syncInstallmentReminders() async {
    if (kIsWeb || testMode) return;
    try {
      for (final m in _s.readList('inst_reminders')) {
        await Reminders.instance.cancel((m['id'] as num).toInt());
      }
      final ids = <Map<String, dynamic>>[];
      final now = DateTime.now();
      for (final i in installments.where((i) => i.remind && !i.done)) {
        for (var k = 0; k < 3; k++) {
          final at = DateTime(now.year, now.month + k, i.payDay, 10);
          if (k == 0 && i.paidIn(now)) continue;
          final id = Reminders.idFor('inst-${i.id}-${at.year}-${at.month}');
          await Reminders.instance.schedule(
            id: id,
            title: tr('قسط ${i.name}: ${Fmt.money(i.monthly)}', '${i.name} instalment: ${Fmt.money(i.monthly)}'),
            body: tr('باقي ${Fmt.money(i.left)}. سجّل القسط في كنّاش بعد دفعه.', '${Fmt.money(i.left)} left. Record it in Kunnash once paid.'),
            at: at,
          );
          ids.add({'id': id});
        }
      }
      await _s.writeList('inst_reminders', ids);
    } catch (_) {
      // التذكير إضافة، ولا يوقف الحفظ.
    }
  }

  /// تذكير بكل مهمة فيها تذكير، في ساعتها، لمواعيدها القادمة (حتى 6 لكل مهمة و60 يومًا).
  /// التذكير غير دقيق عمدًا (قد يتأخر دقائق)، فلا يحتاج صلاحية المنبهات الدقيقة.
  Future<void> syncTaskReminders() async {
    if (kIsWeb || testMode) return;
    try {
      for (final m in _s.readList('task_reminders')) {
        await Reminders.instance.cancel((m['id'] as num).toInt());
      }
      final ids = <Map<String, dynamic>>[];
      final now = DateTime.now();
      for (final t in tasks.where((t) => t.remind)) {
        for (final day in t.upcoming(now, limit: 6, days: 60)) {
          if (t.stateOn(day) != TaskState.pending) continue;
          final at = DateTime(day.year, day.month, day.day, t.timeMin ~/ 60, t.timeMin % 60);
          if (!at.isAfter(now)) continue;
          if (ids.length >= 120) break;
          final id = Reminders.idFor('task-${t.id}-${TaskItem.dayKey(day)}');
          await Reminders.instance.schedule(
            id: id,
            title: t.title,
            body: tr('مهمة ${TaskCat.of(t.category).ar} · ${t.repeatLabel()}. علّمها «انتهت» في كنّاش.', '${TaskCat.of(t.category).en} task · ${t.repeatLabel()}. Mark it done in Kunnash.'),
            at: at,
          );
          ids.add({'id': id});
        }
      }
      await _s.writeList('task_reminders', ids);
    } catch (_) {
      // التذكير إضافة، ولا يوقف الحفظ.
    }
  }

  // ———— المهام ————

  Future<void> upsertTask(TaskItem t) async {
    final i = tasks.indexWhere((x) => x.id == t.id);
    if (i < 0) {
      tasks.add(t);
    } else {
      tasks[i] = t;
    }
    await save();
  }

  Future<void> markTask(TaskItem t, DateTime day, TaskState s) async {
    t.mark(day, s);
    await save();
  }

  Future<void> removeTask(TaskItem t) async {
    tasks.removeWhere((x) => x.id == t.id);
    await save();
  }

  /// في الاختبارات لا نلمس الإشعارات.
  static bool testMode = false;

  Future<void> setLanguage(String code) async {
    profile.language = code;
    applyPrefs();
    await save();
  }

  Future<void> setCurrency(String code) async {
    profile.currency = code;
    applyPrefs();
    await save();
  }

  // ———— الفئات ————

  TxnCategory category(String id) =>
      categories.firstWhere((c) => c.id == id, orElse: () => categories.firstWhere((c) => c.id == 'other', orElse: () => categories.first));

  List<TxnCategory> categoriesOf(TxnType t) => categories.where((c) => c.type == t).toList();

  // ———— الرصيد ————

  /// الرصيد المتاح: الدخل − المصاريف (غير المدفوعة من صندوق) − ما في الصناديق ± أثر الديون.
  double get balance {
    var b = 0.0;
    for (final t in txns) {
      if (t.type == TxnType.income) {
        b += t.amount;
      } else if (t.potId == null) {
        b -= t.amount;
      }
    }
    for (final p in pots) {
      b -= p.deposited;
    }
    return b + ledger.walletEffect;
  }

  double potBalance(Pot p) =>
      p.deposited - txns.where((t) => t.potId == p.id && t.type == TxnType.expense).fold(0.0, (a, t) => a + t.amount);

  double get potsTotal => pots.fold(0.0, (a, p) => a + potBalance(p));

  bool _inMonth(DateTime d, DateTime m) => d.year == m.year && d.month == m.month;

  List<Txn> txnsIn(DateTime month) => txns.where((t) => _inMonth(t.date, month)).toList()..sort((a, b) => b.date.compareTo(a.date));

  double incomeIn(DateTime month) =>
      txns.where((t) => t.type == TxnType.income && _inMonth(t.date, month)).fold(0.0, (a, t) => a + t.amount);

  double spentIn(DateTime month) =>
      txns.where((t) => t.type == TxnType.expense && _inMonth(t.date, month)).fold(0.0, (a, t) => a + t.amount);

  /// مصاريف الشهر حسب الفئة، الأكبر أولًا.
  List<(TxnCategory, double)> spendingByCategory(DateTime month) {
    final m = <String, double>{};
    for (final t in txns) {
      if (t.type == TxnType.expense && _inMonth(t.date, month)) m[t.categoryId] = (m[t.categoryId] ?? 0) + t.amount;
    }
    final out = [for (final e in m.entries) (category(e.key), e.value)]..sort((a, b) => b.$2.compareTo(a.$2));
    return out;
  }

  // ———— الحركات ————

  Future<void> addTxn(Txn t) async {
    txns.add(t);
    await save();
  }

  Future<void> removeTxn(Txn t) async {
    txns.remove(t);
    await save();
  }

  /// يضيف الراتب تلقائيًا للأشهر التي حلّ فيها يوم الراتب ولم يُضف بعد.
  Future<int> ensureSalary(DateTime now) async {
    if (!profile.autoSalary || profile.income <= 0) return 0;
    final today = DateTime(now.year, now.month, now.day);
    var month = profile.lastSalary == null
        ? DateTime(today.year, today.month)
        : () {
            final p = profile.lastSalary!.split('-');
            return DateTime(int.parse(p[0]), int.parse(p[1]) + 1);
          }();
    var added = 0;
    while (true) {
      final pay = DateTime(month.year, month.month, profile.payday);
      if (pay.isAfter(today)) break;
      txns.add(
        Txn(type: TxnType.income, amount: profile.income, categoryId: 'salary', date: pay, note: tr('الراتب الشهري', 'Monthly salary')),
      );
      profile.lastSalary = monthKey(month);
      added++;
      month = DateTime(month.year, month.month + 1);
      if (added > 24) break;
    }
    if (added > 0) await save();
    return added;
  }

  // ———— الصناديق ————

  Future<void> movePot(Pot p, double amount, {String note = ''}) async {
    p.moves.add(PotMove(amount: amount, note: note));
    await save();
  }

  Future<void> removePot(Pot p) async {
    // ما بقي في الصندوق يرجع للرصيد، والمصاريف التي دُفعت منه تُحسب من الرصيد.
    for (final t in txns.where((t) => t.potId == p.id)) {
      t.potId = null;
    }
    pots.remove(p);
    await save();
  }

  /// يمسح كل البيانات ويرجع التطبيق لأول تشغيل (اللغة تبقى كما هي).
  Future<void> wipe() async {
    final lang = profile.language;
    profile = Profile(language: lang);
    isSetUp = false;
    categories = TxnCategory.defaults();
    txns = [];
    pots = [];
    ledger = Ledger();
    subs = [];
    groups = [];
    shopping = [];
    notes = [];
    accounts = [];
    installments = [];
    tasks = [];
    applyPrefs();
    await save();
  }

  /// يستبدل بيانات الهاتف بنسخة محفوظة (من الحساب أو نسخة احتياطية).
  Future<void> importMap(Map<String, dynamic> m) async {
    List<T> list<T>(String k, T Function(Map<String, dynamic>) f) {
      final out = <T>[];
      for (final e in (m[k] as List? ?? const [])) {
        try {
          out.add(f(Map<String, dynamic>.from(e as Map)));
        } catch (_) {}
      }
      return out;
    }

    final lang = profile.language;
    final photo = profile.photo;
    profile = Profile.fromJson(Map<String, dynamic>.from(m['profile'] as Map? ?? const {}));
    profile.language = lang; // لغة الهاتف الحالية تبقى
    profile.photo = photo; // الصورة ملف على هذا الهاتف
    final cats = list('categories', TxnCategory.fromJson);
    categories = cats.isEmpty ? TxnCategory.defaults() : cats;
    txns = list('txns', Txn.fromJson);
    pots = list('pots', Pot.fromJson);
    ledger = Ledger(people: list('people', Person.fromJson), entries: list('debt_entries', DebtEntry.fromJson));
    subs = list('subs', Subscription.fromJson);
    groups = list('groups', Group.fromJson);
    shopping = list('shopping', ShopItem.fromJson);
    notes = list('notes', Note.fromJson);
    accounts = list('accounts', Account.fromJson);
    installments = list('installments', Installment.fromJson);
    tasks = list('tasks', TaskItem.fromJson);
    isSetUp = true;
    applyPrefs();
    await save();
  }

  Map<String, dynamic> exportMap() => {
        'v': 1,
        'profile': profile.toJson(),
        'categories': categories.map((e) => e.toJson()).toList(),
        'txns': txns.map((e) => e.toJson()).toList(),
        'pots': pots.map((e) => e.toJson()).toList(),
        'people': ledger.people.map((e) => e.toJson()).toList(),
        'debt_entries': ledger.entries.map((e) => e.toJson()).toList(),
        'subs': subs.map((e) => e.toJson()).toList(),
        'groups': groups.map((e) => e.toJson()).toList(),
        'shopping': shopping.map((e) => e.toJson()).toList(),
        'notes': notes.map((e) => e.toJson()).toList(),
        'accounts': accounts.map((e) => e.toJson()).toList(),
        'installments': installments.map((e) => e.toJson()).toList(),
        'tasks': tasks.map((e) => e.toJson()).toList(),
      };

  /// للنسخ الاحتياطي: كل البيانات كنص JSON.
  String exportJson() => const JsonEncoder.withIndent(' ').convert(exportMap());
}


/// تذكير محسوب (قبل جدولته).
class PlannedReminder {
  PlannedReminder(this.id, this.title, this.body, this.at);
  final int id;
  final String title;
  final String body;
  final DateTime at;
}
