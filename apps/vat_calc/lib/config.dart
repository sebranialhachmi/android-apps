import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'حاسبة الضريبة 15%',
  packageName: 'com.bilalapps.vat',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/vat_calc.md',
  seedColor: Color(0xFF1C7ED6),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'التطبيق غير تابع لهيئة الزكاة والضريبة والجمارك. النتائج للاسترشاد، وتحقق من فاتورتك الرسمية.',
  icon: Icons.percent_rounded,
  tagline: 'ضريبة 15% في ثانية',
  onboarding: [
    OnboardingItem(
      icon: Icons.add_circle_rounded,
      title: 'أضف الضريبة',
      body: 'اكتب المبلغ قبل الضريبة واعرف الإجمالي مباشرة.',
    ),
    OnboardingItem(
      icon: Icons.remove_circle_rounded,
      title: 'استخرج الضريبة',
      body: 'من المبلغ الشامل، اعرف قيمة الضريبة والمبلغ الأصلي.',
    ),
    OnboardingItem(
      icon: Icons.receipt_long_rounded,
      title: 'فاتورة سريعة',
      body: 'أضف عدة أصناف وخصمًا، وشارك الفاتورة.',
    ),
  ],
);
