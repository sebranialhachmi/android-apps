import 'package:flutter/material.dart';

import 'ads/ad_ids.dart';
import 'lang.dart';

/// إعدادات كل تطبيق في مكان واحد.
///
/// كل تطبيق يُنشئ نسخة واحدة من هذا الكلاس في `lib/config.dart` الخاص به.
class AppConfig {
  const AppConfig({
    required this.appName,
    required this.packageName,
    required this.privacyPolicyUrl,
    required this.seedColor,
    this.bannerAdUnitId = TestAdIds.banner,
    this.interstitialAdUnitId = TestAdIds.interstitial,
    this.interstitialMinGap = const Duration(minutes: 3),
    this.disclaimer,
    this.contactEmail,
    this.icon = Icons.apps_rounded,
    this.tagline,
    this.onboarding = const [],
    this.appNameEn,
    this.taglineEn,
    this.disclaimerEn,
    this.logoAsset,
    this.usesCurrency = false,
    this.englishReady = false,
  });

  /// التطبيق يعرض مبالغ: نسأل عن العملة أول مرة، ونضع اختيارها في الإعدادات.
  final bool usesCurrency;

  /// واجهة التطبيق مترجمة للإنجليزية: نضع اختيار اللغة.
  final bool englishReady;

  /// صورة شعار من ملفات التطبيق (مثل assets/logo.png) تظهر بدل الأيقونة في شاشة البداية والإعدادات.
  final String? logoAsset;

  /// الشعار إن وُجد، وإلا الأيقونة بلون التطبيق.
  Widget mark(double size, {Color? color}) => logoAsset != null
      ? Image.asset(logoAsset!, width: size * 1.6, height: size * 1.6)
      : Icon(icon, size: size, color: color);

  /// الاسم والجملة والتنبيه بالإنجليزية، للتطبيقات التي تدعم تغيير اللغة.
  final String? appNameEn;
  final String? taglineEn;
  final String? disclaimerEn;

  String get name => CoreLang.isEn ? (appNameEn ?? appName) : appName;
  String? get taglineText => CoreLang.isEn ? (taglineEn ?? tagline) : tagline;
  String? get disclaimerText => CoreLang.isEn ? (disclaimerEn ?? disclaimer) : disclaimer;

  /// أيقونة التطبيق داخل الواجهة (شاشة البداية والترحيب والإعدادات).
  final IconData icon;

  /// جملة قصيرة تحت اسم التطبيق في شاشة البداية.
  final String? tagline;

  /// صفحات الترحيب التي تظهر عند أول فتح للتطبيق فقط.
  final List<OnboardingItem> onboarding;

  /// اسم التطبيق كما يظهر داخل التطبيق.
  final String appName;

  /// معرّف التطبيق في Google Play (applicationId)، يُستعمل لرابط التقييم والمشاركة.
  final String packageName;

  /// رابط سياسة الخصوصية بعد رفعها على موقعك.
  final String privacyPolicyUrl;

  /// اللون الأساسي للتطبيق، ومنه تُبنى ألوان الواجهة كلها.
  final Color seedColor;

  /// معرّف وحدة إعلان البانر. اتركه على التجريبي حتى تنشئ وحدتك في AdMob.
  final String bannerAdUnitId;

  /// معرّف وحدة الإعلان البيني (ملء الشاشة).
  final String interstitialAdUnitId;

  /// أقل مدة بين إعلانين بينيين، حتى لا يزعج المستخدم.
  final Duration interstitialMinGap;

  /// نص تنبيه يظهر في صفحة الإعدادات (مثل: التطبيق غير تابع لأي جهة حكومية).
  final String? disclaimer;

  /// بريد التواصل، يظهر في صفحة الإعدادات إن وضعته.
  final String? contactEmail;

  String get playStoreUrl => 'https://play.google.com/store/apps/details?id=$packageName';
}

/// صفحة واحدة من صفحات الترحيب.
class OnboardingItem {
  const OnboardingItem({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;
}
