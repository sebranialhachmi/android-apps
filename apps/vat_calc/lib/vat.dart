/// حساب ضريبة القيمة المضافة لأي بلد. النسبة الافتراضية من بلد الهاتف، ويمكن تغييرها أو كتابة نسبة أخرى.
library;

import 'dart:ui' as ui;

class VatLine {
  VatLine(this.label, this.net, this.vat);
  final String label;
  final double net;
  final double vat;
  double get gross => net + vat;
}

/// يضيف الضريبة على مبلغ قبل الضريبة.
VatLine addVat(double net, double rate, [String label = '']) => VatLine(label, net, net * rate);

/// يستخرج الضريبة من مبلغ شامل.
VatLine extractVat(double gross, double rate, [String label = '']) {
  final net = gross / (1 + rate);
  return VatLine(label, net, gross - net);
}

/// صنف في فاتورة: سعر الوحدة × الكمية، والسعر قد يكون شاملًا أو قبل الضريبة.
class InvoiceItem {
  InvoiceItem({required this.name, required this.price, this.qty = 1, this.priceIncludesVat = false});
  String name;
  double price;
  double qty;
  bool priceIncludesVat;

  VatLine line(double rate) {
    final total = price * qty;
    return priceIncludesVat ? extractVat(total, rate, name) : addVat(total, rate, name);
  }
}

class InvoiceTotals {
  InvoiceTotals(this.net, this.vat);
  final double net;
  final double vat;
  double get gross => net + vat;

  static InvoiceTotals of(List<InvoiceItem> items, double rate, {double discount = 0}) {
    var net = 0.0;
    for (final i in items) {
      net += i.line(rate).net;
    }
    // الخصم يُطرح قبل الضريبة.
    net = (net - discount).clamp(0, double.infinity).toDouble();
    return InvoiceTotals(net, net * rate);
  }
}

/// النسب العامة في الدول العربية (البلد، النسبة، رمز البلد).
const vatCountries = <(String, double, String)>[
  ('الجزائر', 0.19, 'DZ'),
  ('المغرب', 0.20, 'MA'),
  ('تونس', 0.19, 'TN'),
  ('مصر', 0.14, 'EG'),
  ('السعودية', 0.15, 'SA'),
  ('الإمارات', 0.05, 'AE'),
  ('عُمان', 0.05, 'OM'),
  ('البحرين', 0.10, 'BH'),
  ('الأردن', 0.16, 'JO'),
  ('لبنان', 0.11, 'LB'),
  ('موريتانيا', 0.16, 'MR'),
];

final vatRates = <double, String>{
  for (final c in vatCountries) c.$2: '${[for (final x in vatCountries.where((x) => x.$2 == c.$2)) x.$1].join(' و')} ${(c.$2 * 100).round()}%',
};

/// النسبة الافتراضية حسب بلد الهاتف، وإلا 15%.
double defaultVatRate() {
  final cc = ui.PlatformDispatcher.instance.locale.countryCode?.toUpperCase();
  for (final c in vatCountries) {
    if (c.$3 == cc) return c.$2;
  }
  return 0.15;
}
