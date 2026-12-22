/// الوحدات وتحويلها. كل فئة لها وحدة أساس، وكل وحدة معاملها إلى الأساس.
library;

class Unit {
  const Unit(this.id, this.name, this.symbol, this.factor);
  final String id;
  final String name;
  final String symbol;

  /// كم وحدة أساس في وحدة واحدة من هذه.
  final double factor;
}

class Category {
  const Category(this.id, this.name, this.units, {this.temperature = false});
  final String id;
  final String name;
  final List<Unit> units;
  final bool temperature;

  Unit unit(String id) => units.firstWhere((u) => u.id == id, orElse: () => units.first);
}

const categories = <Category>[
  Category('length', 'الطول', [
    Unit('mm', 'مليمتر', 'مم', 0.001),
    Unit('cm', 'سنتيمتر', 'سم', 0.01),
    Unit('m', 'متر', 'م', 1),
    Unit('km', 'كيلومتر', 'كم', 1000),
    Unit('in', 'إنش', 'in', 0.0254),
    Unit('ft', 'قدم', 'ft', 0.3048),
    Unit('yd', 'ياردة', 'yd', 0.9144),
    Unit('mi', 'ميل', 'mi', 1609.344),
    Unit('nmi', 'ميل بحري', 'nmi', 1852),
  ]),
  Category('weight', 'الوزن', [
    Unit('mg', 'مليغرام', 'ملغ', 0.000001),
    Unit('g', 'غرام', 'غ', 0.001),
    Unit('kg', 'كيلوغرام', 'كغ', 1),
    Unit('t', 'طن', 'طن', 1000),
    Unit('lb', 'رطل (باوند)', 'lb', 0.45359237),
    Unit('oz', 'أونصة', 'oz', 0.028349523125),
    Unit('ct', 'قيراط ذهب', 'ct', 0.0002),
  ]),
  Category('area', 'المساحة', [
    Unit('m2', 'متر مربع', 'م²', 1),
    Unit('km2', 'كيلومتر مربع', 'كم²', 1000000),
    Unit('ha', 'هكتار', 'هـ', 10000),
    Unit('dunam', 'دونم (1000 م²)', 'دونم', 1000),
    Unit('dunam_iq', 'دونم عراقي (2500 م²)', 'دونم ع', 2500),
    Unit('feddan', 'فدان (مصر)', 'فدان', 4200.83),
    Unit('qirat', 'قيراط أرض (مصر)', 'قيراط', 175.035),
    Unit('acre', 'إيكر', 'ac', 4046.8564224),
    Unit('ft2', 'قدم مربع', 'ft²', 0.09290304),
  ]),
  Category('volume', 'الحجم', [
    Unit('ml', 'مليلتر', 'مل', 0.001),
    Unit('l', 'لتر', 'ل', 1),
    Unit('m3', 'متر مكعب', 'م³', 1000),
    Unit('gal_us', 'غالون أمريكي', 'gal', 3.785411784),
    Unit('gal_uk', 'غالون بريطاني', 'gal UK', 4.54609),
    Unit('cup', 'كوب', 'كوب', 0.2365882365),
    Unit('tbsp', 'ملعقة كبيرة', 'م.ك', 0.01478676478125),
    Unit('tsp', 'ملعقة صغيرة', 'م.ص', 0.00492892159375),
  ]),
  Category('temp', 'الحرارة', [
    Unit('c', 'مئوية', '°C', 1),
    Unit('f', 'فهرنهايت', '°F', 1),
    Unit('k', 'كلفن', 'K', 1),
  ], temperature: true),
  Category('speed', 'السرعة', [
    Unit('kmh', 'كيلومتر/ساعة', 'كم/س', 1 / 3.6),
    Unit('ms', 'متر/ثانية', 'م/ث', 1),
    Unit('mph', 'ميل/ساعة', 'mph', 0.44704),
    Unit('kn', 'عقدة', 'kn', 1852 / 3600),
  ]),
];

Category categoryOf(String id) => categories.firstWhere((c) => c.id == id, orElse: () => categories.first);

double _toCelsius(String id, double v) => switch (id) {
  'f' => (v - 32) * 5 / 9,
  'k' => v - 273.15,
  _ => v,
};

double _fromCelsius(String id, double c) => switch (id) {
  'f' => c * 9 / 5 + 32,
  'k' => c + 273.15,
  _ => c,
};

double convert(Category cat, double value, String from, String to) {
  if (cat.temperature) return _fromCelsius(to, _toCelsius(from, value));
  return value * cat.unit(from).factor / cat.unit(to).factor;
}

/// عرض الرقم بلا أصفار زائدة، وبدقة مناسبة لحجمه.
String formatNumber(double v) {
  if (v.isNaN || v.isInfinite) return '--';
  final a = v.abs();
  if (a != 0 && (a < 0.0001 || a >= 1e12)) return v.toStringAsExponential(4);
  final digits = a >= 1000 ? 2 : (a >= 1 ? 4 : 6);
  var s = v.toStringAsFixed(digits);
  if (s.contains('.')) s = s.replaceFirst(RegExp(r'\.?0+$'), '');
  final parts = s.split('.');
  final intPart = parts[0].replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
  return parts.length > 1 ? '$intPart.${parts[1]}' : intPart;
}

/// مفضلة: فئة ووحدتان.
class Favorite {
  const Favorite(this.cat, this.from, this.to);
  final String cat, from, to;
  String get key => '$cat|$from|$to';
  static Favorite? parse(String s) {
    final p = s.split('|');
    return p.length == 3 ? Favorite(p[0], p[1], p[2]) : null;
  }
}
