import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/shopping.dart';

void main() {
  test('إدخال سريع بالكمية', () {
    expect(parseQuick('طماطم 2'), ('طماطم', 2.0));
    expect(parseQuick('3 حليب'), ('حليب', 3.0));
    expect(parseQuick('رز ×5'), ('رز', 5.0));
    expect(parseQuick('خبز'), ('خبز', 1.0));
    expect(parseQuick('زيت ١.٥'), ('زيت', 1.5));
  });

  test('المجموع والترتيب والحفظ', () {
    final l = ShopList(id: 'a', name: 'البيت', items: [
      Item(id: '1', name: 'رز', qty: 2, price: 30),
      Item(id: '2', name: 'خبز', done: true, price: 2),
      Item(id: '3', name: 'حليب', qty: 3, price: 6),
    ]);
    expect(l.total, 80);
    expect(l.remainingTotal, 78);
    expect(l.sorted.last.name, 'خبز');
    expect(l.progress, closeTo(1 / 3, 1e-9));
    final back = ShopList.fromJson(l.toJson());
    expect(back.items.length, 3);
    expect(back.total, 80);
    l.clearDone();
    expect(l.items.length, 2);
    expect(l.shareText('x'), contains('رز × 2'));
  });
}
