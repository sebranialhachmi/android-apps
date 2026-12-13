/// حساب ضريبة القيمة المضافة. النسبة الافتراضية 15% (السعودية)،
/// ويمكن تغييرها لدول الخليج الأخرى (الإمارات والبحرين 10% أو 5%، عُمان 5%).
library;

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

final vatRates = <double, String>{
  0.15: 'السعودية 15%',
  0.10: 'البحرين 10%',
  0.05: 'الإمارات وعُمان 5%',
};
