import 'package:flutter/foundation.dart';

/// لغة الواجهة: العربية افتراضيًا، والتطبيق الذي يدعم الإنجليزية يغيّرها من CoreLang.code.
abstract final class CoreLang {
  static final ValueNotifier<String> code = ValueNotifier('ar');
  static bool get isEn => code.value == 'en';
}

/// يرجع النص العربي أو الإنجليزي حسب اللغة الحالية.
String tr(String ar, String en) => CoreLang.isEn ? en : ar;
