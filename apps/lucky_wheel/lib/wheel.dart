import 'dart:math' as math;

const twoPi = math.pi * 2;

/// زاوية الدوران (مع اتجاه عقارب الساعة) التي توقف المؤشر العلوي في منتصف القطعة [index].
/// القطعة 0 تبدأ من الأعلى وتتجه مع عقارب الساعة.
double targetRotation({required int index, required int count, required double from, int turns = 6}) {
  final seg = twoPi / count;
  final center = (index + .5) * seg;
  final base = (from / twoPi).ceil() * twoPi + turns * twoPi;
  return base - center;
}

/// أي قطعة تحت المؤشر العلوي عند هذا الدوران.
int indexAt(double rotation, int count) {
  final seg = twoPi / count;
  var a = (-rotation) % twoPi;
  if (a < 0) a += twoPi;
  return (a / seg).floor() % count;
}

/// سحب [n] أسماء مختلفة بترتيب عشوائي.
List<String> drawMany(List<String> items, int n, math.Random rnd) {
  final copy = [...items]..shuffle(rnd);
  return copy.take(n.clamp(0, copy.length)).toList();
}

class WheelList {
  WheelList({required this.id, required this.name, required this.items});
  final String id;
  String name;
  List<String> items;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'items': items};
  factory WheelList.fromJson(Map<String, dynamic> j) => WheelList(
        id: j['id'] as String? ?? '',
        name: j['name'] as String? ?? '',
        items: (j['items'] as List? ?? []).map((e) => '$e').toList(),
      );
}

List<WheelList> defaultLists() => [
      WheelList(id: 'pay', name: 'مين يدفع الحساب؟', items: ['أحمد', 'محمد', 'خالد', 'سعد', 'فهد']),
      WheelList(id: 'food', name: 'وش نتغدى اليوم؟', items: ['كبسة', 'مندي', 'برجر', 'بيتزا', 'شاورما', 'سمك']),
      WheelList(id: 'yesno', name: 'نعم أو لا', items: ['نعم', 'لا']),
    ];
