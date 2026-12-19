/// القوائم الثابتة: العملات، والفئات الافتراضية، وأيقونات وألوان الصناديق.
library;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

class Currency {
  const Currency(this.code, this.ar, this.en, this.nameAr, this.nameEn);
  final String code;
  final String ar; // الرمز في الواجهة العربية
  final String en; // الرمز في الواجهة الإنجليزية
  final String nameAr;
  final String nameEn;

  String get symbol => CoreLang.isEn ? en : ar;
  String get name => tr(nameAr, nameEn);
}

const currencies = [
  Currency('SAR', 'ر.س', 'SAR', 'ريال سعودي', 'Saudi riyal'),
  Currency('AED', 'د.إ', 'AED', 'درهم إماراتي', 'UAE dirham'),
  Currency('KWD', 'د.ك', 'KWD', 'دينار كويتي', 'Kuwaiti dinar'),
  Currency('QAR', 'ر.ق', 'QAR', 'ريال قطري', 'Qatari riyal'),
  Currency('BHD', 'د.ب', 'BHD', 'دينار بحريني', 'Bahraini dinar'),
  Currency('OMR', 'ر.ع', 'OMR', 'ريال عماني', 'Omani rial'),
  Currency('EGP', 'ج.م', 'EGP', 'جنيه مصري', 'Egyptian pound'),
  Currency('DZD', 'د.ج', 'DZD', 'دينار جزائري', 'Algerian dinar'),
  Currency('MAD', 'د.م', 'MAD', 'درهم مغربي', 'Moroccan dirham'),
  Currency('TND', 'د.ت', 'TND', 'دينار تونسي', 'Tunisian dinar'),
  Currency('JOD', 'د.أ', 'JOD', 'دينار أردني', 'Jordanian dinar'),
  Currency('IQD', 'د.ع', 'IQD', 'دينار عراقي', 'Iraqi dinar'),
  Currency('USD', '\$', '\$', 'دولار أمريكي', 'US dollar'),
  Currency('EUR', '€', '€', 'يورو', 'Euro'),
  Currency('GBP', '£', '£', 'جنيه إسترليني', 'British pound'),
  Currency('TRY', '₺', '₺', 'ليرة تركية', 'Turkish lira'),
];

Currency currencyOf(String code) => currencies.firstWhere((c) => c.code == code, orElse: () => currencies.first);

/// أيقونات ثابتة تُحفظ برقمها في القائمة (حتى تبقى الأيقونات مضمّنة في التطبيق).
const iconChoices = <IconData>[
  Icons.restaurant_rounded, // 0
  Icons.directions_car_rounded, // 1
  Icons.receipt_long_rounded, // 2
  Icons.shopping_bag_rounded, // 3
  Icons.local_hospital_rounded, // 4
  Icons.home_rounded, // 5
  Icons.school_rounded, // 6
  Icons.celebration_rounded, // 7
  Icons.card_giftcard_rounded, // 8
  Icons.category_rounded, // 9
  Icons.payments_rounded, // 10
  Icons.add_card_rounded, // 11
  Icons.health_and_safety_rounded, // 12
  Icons.flight_takeoff_rounded, // 13
  Icons.mosque_rounded, // 14
  Icons.child_care_rounded, // 15
  Icons.phone_iphone_rounded, // 16
  Icons.savings_rounded, // 17
  Icons.local_cafe_rounded, // 18
  Icons.sports_soccer_rounded, // 19
  Icons.pets_rounded, // 20
  Icons.checkroom_rounded, // 21
  Icons.local_gas_station_rounded, // 22
  Icons.wifi_rounded, // 23
  Icons.volunteer_activism_rounded, // 24
  Icons.build_rounded, // 25
  Icons.warning_amber_rounded, // 26
  Icons.account_balance_rounded, // 27
];

IconData iconAt(int i) => iconChoices[i.clamp(0, iconChoices.length - 1)];

const colorChoices = <Color>[
  Color(0xFFF76707), // برتقالي
  Color(0xFF1C7ED6), // أزرق
  Color(0xFFF59F00), // كهرماني
  Color(0xFFD6336C), // وردي
  Color(0xFFE03131), // أحمر
  Color(0xFF8D6E63), // بني
  Color(0xFF4263EB), // نيلي
  Color(0xFFAE3EC9), // بنفسجي
  Color(0xFF12B886), // فيروزي
  Color(0xFF868E96), // رمادي
  Color(0xFF2F9E44), // أخضر
  Color(0xFF0C8599), // أزرق مخضر
];

Color colorAt(int i) => colorChoices[i.clamp(0, colorChoices.length - 1)];

enum TxnType { expense, income }

/// الفئات الافتراضية: (id، عربي، إنجليزي، أيقونة، لون، نوع).
const defaultCategories = [
  ('food', 'طعام', 'Food', 0, 0, TxnType.expense),
  ('transport', 'مواصلات', 'Transport', 1, 1, TxnType.expense),
  ('bills', 'فواتير', 'Bills', 2, 2, TxnType.expense),
  ('shopping', 'تسوّق', 'Shopping', 3, 3, TxnType.expense),
  ('health', 'صحة', 'Health', 4, 4, TxnType.expense),
  ('home', 'بيت', 'Home', 5, 5, TxnType.expense),
  ('education', 'تعليم', 'Education', 6, 6, TxnType.expense),
  ('fun', 'ترفيه', 'Fun', 7, 7, TxnType.expense),
  ('gifts', 'هدايا وعائلة', 'Gifts & family', 8, 8, TxnType.expense),
  ('other', 'أخرى', 'Other', 9, 9, TxnType.expense),
  ('salary', 'راتب', 'Salary', 10, 10, TxnType.income),
  ('income_other', 'دخل آخر', 'Other income', 11, 8, TxnType.income),
];

/// صناديق مقترحة عند إنشاء صندوق جديد: (عربي، إنجليزي، أيقونة، لون).
const potPresets = [
  ('العلاج', 'Medical', 12, 4),
  ('الطوارئ', 'Emergency', 26, 0),
  ('السفر', 'Travel', 13, 1),
  ('الحج والعمرة', 'Hajj & Umrah', 14, 11),
  ('الأولاد', 'Kids', 15, 3),
  ('التعليم', 'Education', 6, 6),
  ('السيارة', 'Car', 1, 9),
  ('جوال جديد', 'New phone', 16, 7),
];
