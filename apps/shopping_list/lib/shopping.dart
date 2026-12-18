import 'package:app_core/app_core.dart';

class Item {
  Item({required this.id, required this.name, this.qty = 1, this.price = 0, this.done = false});
  final String id;
  String name;
  double qty;
  double price; // سعر الوحدة، 0 = غير معروف
  bool done;

  double get total => qty * price;

  Map<String, dynamic> toJson() => {'id': id, 'n': name, 'q': qty, 'p': price, 'd': done};
  factory Item.fromJson(Map<String, dynamic> j) => Item(
        id: j['id'] as String,
        name: j['n'] as String,
        qty: (j['q'] as num?)?.toDouble() ?? 1,
        price: (j['p'] as num?)?.toDouble() ?? 0,
        done: j['d'] as bool? ?? false,
      );
}

class ShopList {
  ShopList({required this.id, required this.name, List<Item>? items}) : items = items ?? [];
  final String id;
  String name;
  final List<Item> items;

  int get doneCount => items.where((i) => i.done).length;
  double get total => items.fold(0, (a, i) => a + i.total);
  double get remainingTotal => items.where((i) => !i.done).fold(0, (a, i) => a + i.total);
  double get progress => items.isEmpty ? 0 : doneCount / items.length;

  /// غير المشتراة أولًا بترتيب الإضافة، ثم المشتراة.
  List<Item> get sorted => [...items.where((i) => !i.done), ...items.where((i) => i.done)];

  void clearDone() => items.removeWhere((i) => i.done);

  String shareText(String appName) {
    final b = StringBuffer('🛒 $name\n');
    for (final i in sorted) {
      final q = i.qty == 1 ? '' : ' × ${Fmt.number(i.qty)}';
      b.writeln('${i.done ? '✅' : '▫️'} ${i.name}$q');
    }
    if (total > 0) b.writeln('\nالمجموع التقريبي: ${Fmt.money(total)}');
    b.write('\nمن تطبيق $appName');
    return b.toString();
  }

  Map<String, dynamic> toJson() => {'id': id, 'n': name, 'i': items.map((e) => e.toJson()).toList()};
  factory ShopList.fromJson(Map<String, dynamic> j) => ShopList(
        id: j['id'] as String,
        name: j['n'] as String,
        items: [for (final e in (j['i'] as List? ?? const [])) Item.fromJson(Map<String, dynamic>.from(e as Map))],
      );
}

/// "طماطم 2" أو "2 طماطم" أو "حليب ×3" ← (الاسم، الكمية).
(String, double) parseQuick(String raw) {
  const ar = '٠١٢٣٤٥٦٧٨٩';
  var s = raw.trim().replaceAll('×', ' ').replaceAll('٫', '.').replaceAll(RegExp(r'\s+'), ' ');
  for (var d = 0; d < 10; d++) {
    s = s.replaceAll(ar[d], '$d');
  }
  final end = RegExp(r'^(.*\S)\s+(\d+(?:[.,]\d+)?)$').firstMatch(s);
  if (end != null) return (end.group(1)!, Fmt.parse(end.group(2)!) ?? 1);
  final start = RegExp(r'^(\d+(?:[.,]\d+)?)\s+(.+)$').firstMatch(s);
  if (start != null) return (start.group(2)!, Fmt.parse(start.group(1)!) ?? 1);
  return (s, 1);
}

const suggestions = [
  'خبز', 'حليب', 'بيض', 'رز', 'دجاج', 'لحم', 'طماطم', 'بصل', 'بطاطس', 'خيار',
  'زيت', 'سكر', 'شاي', 'قهوة', 'تمر', 'لبن', 'جبن', 'ماء', 'مناديل', 'صابون',
];
