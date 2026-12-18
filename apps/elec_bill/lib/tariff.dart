/// تعرفة الكهرباء في السعودية (هللة لكل كيلوواط ساعة) حسب جدول التعرفة المنشور.
/// الشريحة الأولى حتى 6000 كيلوواط في الشهر، وما زاد عليها بسعر الشريحة الثانية.
class Category {
  const Category(this.id, this.name, this.tiers);
  final String id;
  final String name;

  /// كل شريحة: (الحد الأعلى بالكيلوواط في 30 يومًا، السعر بالريال). آخر شريحة بلا حد.
  final List<(double, double)> tiers;
}

const double _inf = double.infinity;

const categories = [
  Category('res', 'سكني', [(6000, .18), (_inf, .30)]),
  Category('com', 'تجاري', [(6000, .20), (_inf, .30)]),
  Category('agr', 'زراعي وخيري', [(6000, .16), (_inf, .20)]),
  Category('gov', 'حكومي', [(_inf, .32)]),
  Category('ind', 'صناعي', [(_inf, .18)]),
];

/// رسوم قراءة العداد وصيانته وإعداد الفاتورة شهريًا حسب سعة القاطع (أمبير).
const meterFees = [
  ('أقل من 100 أمبير', 10.0),
  ('100 إلى أقل من 200', 15.0),
  ('200 إلى أقل من 300', 21.0),
  ('300 إلى أقل من 400', 22.0),
  ('400 أمبير', 25.0),
  ('أكثر من 400', 30.0),
];

const vatRate = 0.15;

class TierLine {
  const TierLine(this.kwh, this.rate);
  final double kwh;
  final double rate;
  double get cost => kwh * rate;
}

class Bill {
  const Bill({required this.lines, required this.fee, required this.days});
  final List<TierLine> lines;
  final double fee;
  final int days;

  double get kwh => lines.fold(0, (s, l) => s + l.kwh);
  double get energy => lines.fold(0, (s, l) => s + l.cost);
  double get feeForPeriod => fee * days / 30;
  double get beforeVat => energy + feeForPeriod;
  double get vat => beforeVat * vatRate;
  double get total => beforeVat + vat;
}

/// يحسب الفاتورة. حدود الشرائح تتناسب مع عدد أيام الفاتورة (6000 لكل 30 يومًا).
Bill calcBill(double kwh, Category c, double fee, {int days = 30}) {
  final lines = <TierLine>[];
  var left = kwh < 0 ? 0.0 : kwh;
  var prev = 0.0;
  for (final (limit, rate) in c.tiers) {
    if (left <= 0) break;
    final cap = limit.isInfinite ? double.infinity : limit * days / 30;
    final size = cap - prev;
    final take = left < size ? left : size;
    lines.add(TierLine(take, rate));
    left -= take;
    prev = cap;
  }
  return Bill(lines: lines, fee: fee, days: days);
}

/// جهاز في حاسبة الأجهزة.
class Appliance {
  Appliance({required this.name, required this.watts, required this.hours, this.count = 1});
  String name;
  double watts;
  double hours;
  int count;

  double get monthlyKwh => watts * hours * count * 30 / 1000;

  Map<String, dynamic> toJson() => {'n': name, 'w': watts, 'h': hours, 'c': count};
  factory Appliance.fromJson(Map<String, dynamic> j) => Appliance(
        name: j['n'] as String? ?? '',
        watts: (j['w'] as num?)?.toDouble() ?? 0,
        hours: (j['h'] as num?)?.toDouble() ?? 0,
        count: (j['c'] as num?)?.toInt() ?? 1,
      );
}

/// أجهزة شائعة بقدرة تقريبية (واط).
const presets = [
  ('مكيف سبليت 18 ألف وحدة', 1800.0, 10.0),
  ('مكيف شباك 24 ألف وحدة', 2600.0, 10.0),
  ('ثلاجة', 180.0, 24.0),
  ('سخان ماء', 1500.0, 3.0),
  ('غسالة ملابس', 500.0, 1.0),
  ('تلفزيون', 120.0, 5.0),
  ('إضاءة LED', 10.0, 8.0),
  ('فرن كهربائي', 2000.0, 1.0),
  ('مكواة', 1000.0, 0.5),
  ('كمبيوتر', 200.0, 6.0),
];
