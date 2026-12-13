import 'package:flutter_test/flutter_test.dart';
import 'package:vat_calc/vat.dart';

void main() {
  test('إضافة واستخراج 15%', () {
    expect(addVat(200, 0.15).gross, closeTo(230, 1e-9));
    final e = extractVat(230, 0.15);
    expect(e.net, closeTo(200, 1e-9));
    expect(e.vat, closeTo(30, 1e-9));
  });

  test('فاتورة بأصناف مختلطة وخصم', () {
    final items = [
      InvoiceItem(name: 'أ', price: 50, qty: 2),
      InvoiceItem(name: 'ب', price: 115, priceIncludesVat: true),
    ];
    final t = InvoiceTotals.of(items, 0.15, discount: 20);
    expect(t.net, closeTo(180, 1e-9));
    expect(t.vat, closeTo(27, 1e-9));
    expect(t.gross, closeTo(207, 1e-9));
  });
}
