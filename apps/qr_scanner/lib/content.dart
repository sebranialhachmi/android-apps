/// نوع محتوى الرمز الممسوح، لنعرض الإجراء المناسب.
enum Kind { url, wifi, phone, email, sms, geo, contact, product, text }

class ScanContent {
  ScanContent(this.raw) : kind = detect(raw);
  final String raw;
  final Kind kind;

  static Kind detect(String s) {
    final t = s.trim();
    final l = t.toLowerCase();
    if (l.startsWith('http://') || l.startsWith('https://') || RegExp(r'^www\.[^\s]+\.[a-z]{2,}', caseSensitive: false).hasMatch(t)) return Kind.url;
    if (l.startsWith('wifi:')) return Kind.wifi;
    if (l.startsWith('tel:')) return Kind.phone;
    if (l.startsWith('mailto:') || l.startsWith('matmsg:')) return Kind.email;
    if (l.startsWith('smsto:') || l.startsWith('sms:')) return Kind.sms;
    if (l.startsWith('geo:')) return Kind.geo;
    if (l.startsWith('begin:vcard') || l.startsWith('mecard:')) return Kind.contact;
    if (RegExp(r'^\d{8}$|^\d{12,14}$').hasMatch(t)) return Kind.product;
    return Kind.text;
  }

  String get label => switch (kind) {
        Kind.url => 'رابط',
        Kind.wifi => 'شبكة واي فاي',
        Kind.phone => 'رقم هاتف',
        Kind.email => 'بريد إلكتروني',
        Kind.sms => 'رسالة SMS',
        Kind.geo => 'موقع على الخريطة',
        Kind.contact => 'جهة اتصال',
        Kind.product => 'باركود منتج',
        Kind.text => 'نص',
      };

  /// الرابط مع https إن كان يبدأ بـ www.
  String get url => raw.trim().toLowerCase().startsWith('www.') ? 'https://${raw.trim()}' : raw.trim();

  String? get host => Uri.tryParse(url)?.host;

  /// تحذير إضافي قبل فتح الرابط: اتصال غير مشفّر، أو اسم موقع فيه حروف غير لاتينية
  /// قد تُستعمل لتقليد موقع معروف (مثل بنك أو متجر).
  String? get urlWarning {
    if (kind != Kind.url) return null;
    final h = host ?? '';
    if (h.contains('%') || h.runes.any((r) => r > 127) || h.split('.').any((p) => p.startsWith('xn--'))) {
      return 'انتبه: اسم هذا الموقع فيه حروف غير معتادة وقد يقلّد موقعًا معروفًا.';
    }
    if (url.toLowerCase().startsWith('http://')) {
      return 'انتبه: هذا الرابط غير مشفّر (http)، فلا تُدخل فيه أي بيانات شخصية.';
    }
    return null;
  }

  /// حقول شبكة الواي فاي: S=الاسم، P=كلمة المرور، T=نوع الحماية.
  Map<String, String> get wifi {
    final out = <String, String>{};
    final body = raw.trim().substring(5);
    final re = RegExp(r'([STPH]):((?:\\.|[^;])*);');
    for (final m in re.allMatches(body)) {
      out[m.group(1)!] = m.group(2)!.replaceAllMapped(RegExp(r'\\(.)'), (x) => x.group(1)!);
    }
    return out;
  }

  String get phone => raw.trim().substring(4);

  /// ملخص قصير للسجل.
  String get title => switch (kind) {
        Kind.wifi => wifi['S'] ?? raw,
        // عزل اتجاه الرقم حتى لا تنتقل علامة + إلى آخره في الواجهة العربية.
        Kind.phone => '\u2066$phone\u2069',
        Kind.url => host ?? raw,
        _ => raw.trim().split('\n').first,
      };
}

/// بناء نص رمز QR من الحقول.
String wifiQr(String ssid, String password, {String security = 'WPA', bool hidden = false}) {
  String esc(String v) => v.replaceAllMapped(RegExp(r'([\\;,:"])'), (m) => '\\${m.group(1)}');
  final t = password.isEmpty ? 'nopass' : security;
  return 'WIFI:T:$t;S:${esc(ssid)};${password.isEmpty ? '' : 'P:${esc(password)};'}${hidden ? 'H:true;' : ''};';
}
