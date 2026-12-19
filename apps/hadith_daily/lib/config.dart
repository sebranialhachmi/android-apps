import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'حديث اليوم',
  packageName: 'com.bilalapps.hadith',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/hadith_daily.md',
  seedColor: Color(0xFF0C8599),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'الأحاديث مختارة من الصحيحين والسنن مع ذكر من رواها، وقد تختلف ألفاظ بعض الروايات يسيرًا.',
  icon: Icons.menu_book_rounded,
  tagline: 'حديث نبوي جديد كل يوم',
  onboarding: [
    OnboardingItem(
      icon: Icons.wb_sunny_rounded,
      title: 'حديث كل يوم',
      body: 'حديث قصير صحيح مع مصدره، يتجدد كل يوم.',
    ),
    OnboardingItem(
      icon: Icons.widgets_rounded,
      title: 'على شاشتك الرئيسية',
      body: 'أضف أداة "حديث اليوم" لشاشتك، ويظهر لك الحديث بدون فتح التطبيق.',
    ),
    OnboardingItem(
      icon: Icons.favorite_rounded,
      title: 'احفظ وشارك',
      body: 'احفظ الأحاديث التي تحبها، وشاركها مع أهلك وأصحابك.',
    ),
  ],
);
