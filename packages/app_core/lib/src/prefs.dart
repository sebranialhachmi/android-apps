import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'format.dart';
import 'lang.dart';

/// عملة يختارها المستخدم.
class CoreCurrency {
  const CoreCurrency(this.code, this.ar, this.en, this.nameAr, this.nameEn, this.countries);
  final String code;
  final String ar;
  final String en;
  final String nameAr;
  final String nameEn;

  /// رموز الدول التي تستعمل هذه العملة (لاختيارها تلقائيًا من لغة الهاتف).
  final List<String> countries;

  String get symbol => CoreLang.isEn ? en : ar;
  String get name => tr(nameAr, nameEn);
}

/// العملات مرتبة بلا تفضيل لبلد، ثم الدولار واليورو.
const coreCurrencies = <CoreCurrency>[
  CoreCurrency('DZD', 'د.ج', 'DZD', 'دينار جزائري', 'Algerian dinar', ['DZ']),
  CoreCurrency('MAD', 'د.م', 'MAD', 'درهم مغربي', 'Moroccan dirham', ['MA']),
  CoreCurrency('TND', 'د.ت', 'TND', 'دينار تونسي', 'Tunisian dinar', ['TN']),
  CoreCurrency('LYD', 'د.ل', 'LYD', 'دينار ليبي', 'Libyan dinar', ['LY']),
  CoreCurrency('EGP', 'ج.م', 'EGP', 'جنيه مصري', 'Egyptian pound', ['EG']),
  CoreCurrency('SDG', 'ج.س', 'SDG', 'جنيه سوداني', 'Sudanese pound', ['SD']),
  CoreCurrency('SAR', 'ر.س', 'SAR', 'ريال سعودي', 'Saudi riyal', ['SA']),
  CoreCurrency('AED', 'د.إ', 'AED', 'درهم إماراتي', 'UAE dirham', ['AE']),
  CoreCurrency('KWD', 'د.ك', 'KWD', 'دينار كويتي', 'Kuwaiti dinar', ['KW']),
  CoreCurrency('QAR', 'ر.ق', 'QAR', 'ريال قطري', 'Qatari riyal', ['QA']),
  CoreCurrency('BHD', 'د.ب', 'BHD', 'دينار بحريني', 'Bahraini dinar', ['BH']),
  CoreCurrency('OMR', 'ر.ع', 'OMR', 'ريال عماني', 'Omani rial', ['OM']),
  CoreCurrency('JOD', 'د.أ', 'JOD', 'دينار أردني', 'Jordanian dinar', ['JO', 'PS']),
  CoreCurrency('IQD', 'د.ع', 'IQD', 'دينار عراقي', 'Iraqi dinar', ['IQ']),
  CoreCurrency('SYP', 'ل.س', 'SYP', 'ليرة سورية', 'Syrian pound', ['SY']),
  CoreCurrency('LBP', 'ل.ل', 'LBP', 'ليرة لبنانية', 'Lebanese pound', ['LB']),
  CoreCurrency('YER', 'ر.ي', 'YER', 'ريال يمني', 'Yemeni rial', ['YE']),
  CoreCurrency('MRU', 'أ.م', 'MRU', 'أوقية موريتانية', 'Mauritanian ouguiya', ['MR']),
  CoreCurrency('USD', '\$', '\$', 'دولار أمريكي', 'US dollar', ['US']),
  CoreCurrency('EUR', '€', '€', 'يورو', 'Euro', ['FR', 'DE', 'BE', 'NL', 'ES', 'IT']),
  CoreCurrency('GBP', '£', '£', 'جنيه إسترليني', 'British pound', ['GB']),
  CoreCurrency('TRY', '₺', '₺', 'ليرة تركية', 'Turkish lira', ['TR']),
  CoreCurrency('CAD', 'C\$', 'C\$', 'دولار كندي', 'Canadian dollar', ['CA']),
];

CoreCurrency coreCurrencyOf(String code) => coreCurrencies.firstWhere((c) => c.code == code, orElse: () => coreCurrencies.firstWhere((c) => c.code == 'USD'));

/// إعدادات عامة لكل التطبيقات: المظهر (فاتح/داكن/تلقائي)، اللغة، العملة.
abstract final class CorePrefs {
  static const _themeKey = 'app_core.theme';
  static const _langKey = 'app_core.lang';
  static const _currencyKey = 'app_core.currency';

  /// system أو light أو dark.
  static final ValueNotifier<String> theme = ValueNotifier('system');
  static final ValueNotifier<String> currency = ValueNotifier('USD');

  /// اختار المستخدم العملة بنفسه (أو ما زالت المختارة تلقائيًا).
  static bool currencyChosen = false;
  static bool languageChosen = false;
  static bool loaded = false;

  static Future<void> load({bool applyCurrency = true}) async {
    final p = await SharedPreferences.getInstance();
    theme.value = p.getString(_themeKey) ?? 'system';
    final lang = p.getString(_langKey);
    languageChosen = lang != null;
    if (lang != null) CoreLang.code.value = lang;
    final cur = p.getString(_currencyKey);
    currencyChosen = cur != null;
    currency.value = cur ?? guessCurrency();
    if (applyCurrency) Fmt.currency = coreCurrencyOf(currency.value).symbol;
    loaded = true;
  }

  /// العملة من بلد الهاتف، وإلا الدولار.
  static String guessCurrency() {
    final country = ui.PlatformDispatcher.instance.locale.countryCode?.toUpperCase();
    for (final c in coreCurrencies) {
      if (country != null && c.countries.contains(country)) return c.code;
    }
    return 'USD';
  }

  static Future<void> setTheme(String v) async {
    theme.value = v;
    (await SharedPreferences.getInstance()).setString(_themeKey, v);
  }

  static Future<void> setLanguage(String v) async {
    languageChosen = true;
    CoreLang.code.value = v;
    Fmt.currency = coreCurrencyOf(currency.value).symbol;
    (await SharedPreferences.getInstance()).setString(_langKey, v);
  }

  static Future<void> setCurrency(String code) async {
    currency.value = code;
    currencyChosen = true;
    Fmt.currency = coreCurrencyOf(code).symbol;
    (await SharedPreferences.getInstance()).setString(_currencyKey, code);
  }

  /// هل الوضع الداكن مفعّل الآن (بحسب اختيار المستخدم أو الهاتف).
  static bool get isDark {
    final t = theme.value;
    if (t == 'dark') return true;
    if (t == 'light') return false;
    return ui.PlatformDispatcher.instance.platformBrightness == ui.Brightness.dark;
  }
}
