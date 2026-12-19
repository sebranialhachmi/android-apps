import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'حاسبة المعدل',
  packageName: 'com.bilalapps.gradecalc',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/grade_calc.md',
  seedColor: Color(0xFFE67700),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.school_rounded,
  logoAsset: 'assets/logo.png',
  tagline: 'معدلك في البكالوريا والبيام والجامعة',
  disclaimer: 'المعاملات مأخوذة من القرارات المنشورة، ويمكنك تعديل أي معامل. تحقق دائمًا من كشف نقاطك الرسمي.',
  onboarding: [
    OnboardingItem(
      icon: Icons.workspace_premium_rounded,
      title: 'البكالوريا والبيام',
      body: 'اختر شعبتك، واكتب نقاطك، ونحسب معدلك بالمعاملات الرسمية مع التقدير.',
    ),
    OnboardingItem(
      icon: Icons.menu_book_rounded,
      title: 'معدل الفصل',
      body: 'أضف موادك ومعاملاتها، واحسب معدل أي مادة من التقويم والفروض والاختبار.',
    ),
    OnboardingItem(
      icon: Icons.account_balance_rounded,
      title: 'المعدل الجامعي',
      body: 'GPA بنظام 5 أو 4 كما في الجامعات السعودية، مع المعدل التراكمي.',
    ),
  ],
);
