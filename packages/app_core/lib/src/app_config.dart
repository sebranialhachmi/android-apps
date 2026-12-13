import 'package:flutter/material.dart';

import 'ads/ad_ids.dart';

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
  });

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

  String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName';
}
