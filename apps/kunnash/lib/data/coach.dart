/// جمل ودّية يقولها كنّاش للمستخدم حسب حاله.
library;

import 'package:app_core/app_core.dart';

import 'app_data.dart';

String greeting(String name, DateTime now) {
  final h = now.hour;
  final ar = h < 12 ? 'صباح الخير' : (h < 18 ? 'نهارك سعيد' : 'مساء الخير');
  final en = h < 12 ? 'Good morning' : (h < 18 ? 'Good afternoon' : 'Good evening');
  return name.isEmpty ? tr(ar, en) : tr('$ar يا $name', '$en, $name');
}

/// أهم شيء يقوله كنّاش الآن، في جملة واحدة.
String coachLine(AppData d, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  // قسط قريب أو فات موعده
  for (final i in d.installments.where((i) => !i.done)) {
    final due = i.nextDue(now);
    if (due == null) continue;
    final days = due.difference(today).inDays;
    if (days < 0) return tr('قسط ${i.name} لهذا الشهر لم تسجّله بعد. دفعته؟', 'This month\'s ${i.name} instalment isn\'t recorded yet. Paid it?');
    if (days == 0) return tr('اليوم موعد قسط ${i.name}: ${Fmt.money(i.monthly)}.', '${i.name} instalment is due today: ${Fmt.money(i.monthly)}.');
    if (days <= 3) return tr('قسط ${i.name} بعد $days ${days == 1 ? 'يوم' : 'أيام'}: ${Fmt.money(i.monthly)}.', '${i.name} instalment in $days days: ${Fmt.money(i.monthly)}.');
  }
  // حصالة قريبة من هدفها
  final pots = [
    for (final p in d.pots)
      if (p.target > 0) (p, d.potBalance(p) / p.target),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  for (final (p, r) in pots) {
    if (r >= 1) continue;
    if (r >= .5) {
      final left = p.target - d.potBalance(p);
      return tr('باقي لك ${Fmt.money(left)} وتكمل ${p.name}. أنت في ${(r * 100).floor()}%، واصل!', '${Fmt.money(left)} left to finish ${p.name}. You\'re at ${(r * 100).floor()}%!');
    }
  }
  final month = DateTime(now.year, now.month);
  final income = d.incomeIn(month), spent = d.spentIn(month);
  if (income > 0 && spent > income) {
    return tr('مصروفك هذا الشهر تجاوز دخلك. نراجع أكبر الفئات معًا؟', 'You\'ve spent more than you earned this month. Shall we look at the biggest categories?');
  }
  if (income > 0 && spent > 0 && spent <= income * .5 && now.day >= 15) {
    return tr('صرفت أقل من نصف دخلك حتى الآن هذا الشهر. أحسنت!', 'You\'ve spent less than half your income so far this month. Well done!');
  }
  final owed = d.ledger.totalToReceive;
  if (owed > 0) return tr('لك عند الناس ${Fmt.money(owed)}. تذكّرهم برسالة من صفحة الديون.', 'People owe you ${Fmt.money(owed)}. Remind them from the Debts page.');
  if (d.txns.isEmpty) return tr('سجّل أول مصروف اليوم، وأنا أرتب لك أين يذهب مالك.', 'Add your first expense today and I\'ll show you where your money goes.');
  if (d.pots.isEmpty) return tr('جرّب حصالة لهدف تحبه، مثل جوال جديد أو سفر.', 'Try a savings goal for something you want, like a new phone or a trip.');
  return tr('كل شيء مرتب. سجّل مصاريف اليوم حتى يبقى رصيدك دقيقًا.', 'All tidy. Log today\'s spending to keep your balance accurate.');
}
