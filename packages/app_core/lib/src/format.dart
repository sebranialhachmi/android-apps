import 'package:intl/intl.dart';

/// تنسيق الأرقام والتواريخ بأرقام عادية (0-9) لتكون واضحة للجميع.
class Fmt {
  Fmt._();

  static final _money = NumberFormat('#,##0.##', 'en');
  static final _int = NumberFormat('#,##0', 'en');

  /// رمز العملة الافتراضي، ويغيّره التطبيق الذي يدعم اختيار العملة.
  static String currency = '';

  static String money(num value, [String? currency]) => '${_money.format(value)} ${currency ?? Fmt.currency}'.trim();

  static String number(num value) => _money.format(value);

  static String integer(num value) => _int.format(value);

  static String date(DateTime d) =>
      '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';

  /// يقبل أرقامًا عربية (٠-٩) وفارسية ويحوّلها، ويقبل الفاصلة العربية.
  static double? parse(String input) {
    var s = input.trim();
    if (s.isEmpty) return null;
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    final b = StringBuffer();
    for (final ch in s.split('')) {
      final ai = arabic.indexOf(ch);
      final pi = persian.indexOf(ch);
      if (ai >= 0) {
        b.write(ai);
      } else if (pi >= 0) {
        b.write(pi);
      } else if (ch == '٫') {
        b.write('.');
      } else if (ch == ',' || ch == '٬' || ch == ' ') {
        // فاصل آلاف، نتجاهله
      } else {
        b.write(ch);
      }
    }
    s = b.toString();
    return double.tryParse(s);
  }
}
