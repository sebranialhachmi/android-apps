import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'حاسبة الضريبة',
  packageName: 'com.bilalapps.vat',
  privacyPolicyUrl: 'https://sebranialhachmi.github.io/privacy/vat_calc.html',
  seedColor: Color(0xFF1C7ED6),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'التطبيق غير تابع لأي جهة ضريبية. النتائج للاسترشاد، وتحقق من فاتورتك الرسمية.',
  usesCurrency: true,
  icon: Icons.percent_rounded,
  tagline: 'ضريبة القيمة المضافة في ثانية',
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
