/// أنواع الوقود بسعر افتراضي (ريال للتر) حسب أسعار ديسمبر 2026، ويمكن تعديله.
const fuels = [
  ('بنزين 91', 2.18),
  ('بنزين 95', 2.33),
  ('ديزل', 1.79),
];

/// مسافات تقريبية بين المدن بالكيلومتر (طريق السيارة).
const routes = [
  ('الرياض ← جدة', 950.0),
  ('الرياض ← الدمام', 410.0),
  ('الرياض ← مكة', 870.0),
  ('الرياض ← المدينة', 850.0),
  ('الرياض ← القصيم', 350.0),
  ('الرياض ← أبها', 1000.0),
  ('جدة ← مكة', 80.0),
  ('جدة ← المدينة', 420.0),
  ('مكة ← المدينة', 450.0),
  ('الدمام ← الأحساء', 150.0),
];

/// اللتر لكل 100 كم من كم/لتر.
double l100FromKmPerL(double kmPerL) => kmPerL <= 0 ? 0 : 100 / kmPerL;

class TripResult {
  const TripResult({required this.km, required this.liters, required this.cost, required this.perPerson});
  final double km;
  final double liters;
  final double cost;
  final double perPerson;
}

TripResult tripCost({required double km, required double l100, required double price, bool roundTrip = false, int people = 1}) {
  final d = roundTrip ? km * 2 : km;
  final liters = d * l100 / 100;
  final cost = liters * price;
  return TripResult(km: d, liters: liters, cost: cost, perPerson: cost / (people < 1 ? 1 : people));
}

class FillUp {
  FillUp({required this.id, required this.at, required this.odometer, required this.liters, required this.total, this.full = true});
  final String id;
  final DateTime at;
  final double odometer;
  final double liters;
  final double total;
  final bool full;

  Map<String, dynamic> toJson() => {'id': id, 't': at.toIso8601String(), 'o': odometer, 'l': liters, 'c': total, 'f': full};
  factory FillUp.fromJson(Map<String, dynamic> j) => FillUp(
        id: j['id'] as String? ?? '',
        at: DateTime.tryParse(j['t'] as String? ?? '') ?? DateTime.now(),
        odometer: (j['o'] as num?)?.toDouble() ?? 0,
        liters: (j['l'] as num?)?.toDouble() ?? 0,
        total: (j['c'] as num?)?.toDouble() ?? 0,
        full: j['f'] as bool? ?? true,
      );
}

class Consumption {
  const Consumption(this.km, this.liters, this.cost);
  final double km;
  final double liters;
  final double cost;
  double get kmPerL => liters <= 0 ? 0 : km / liters;
  double get l100 => km <= 0 ? 0 : liters / km * 100;
  double get costPerKm => km <= 0 ? 0 : cost / km;
}

/// الاستهلاك الفعلي من تعبئة كاملة إلى تعبئة كاملة لاحقة.
/// لترات التعبئات الجزئية بينهما تُحسب مع التعبئة الكاملة التالية.
Consumption? realConsumption(List<FillUp> fills) {
  final list = [...fills]..sort((a, b) => a.odometer.compareTo(b.odometer));
  final firstFull = list.indexWhere((f) => f.full);
  if (firstFull < 0) return null;
  var lastFull = -1;
  for (var i = list.length - 1; i > firstFull; i--) {
    if (list[i].full) {
      lastFull = i;
      break;
    }
  }
  if (lastFull < 0) return null;
  final km = list[lastFull].odometer - list[firstFull].odometer;
  if (km <= 0) return null;
  var liters = 0.0, cost = 0.0;
  for (var i = firstFull + 1; i <= lastFull; i++) {
    liters += list[i].liters;
    cost += list[i].total;
  }
  return Consumption(km, liters, cost);
}

/// مجموع ما دفعته في شهر معيّن.
double monthSpend(List<FillUp> fills, int year, int month) =>
    fills.where((f) => f.at.year == year && f.at.month == month).fold(0, (s, f) => s + f.total);
