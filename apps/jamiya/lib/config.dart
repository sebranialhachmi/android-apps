import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  usesCurrency: true,
  appName: 'الجمعية',
  packageName: 'com.bilalapps.jamiya',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/jamiya.md',
  seedColor: Color(0xFF2F7A5C),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'التطبيق للمتابعة فقط ولا يحوّل أموالًا ولا يحتفظ بها. البيانات محفوظة على جهازك.',
  icon: Icons.groups_rounded,
  tagline: 'نظّم جمعيتك بدون نسيان',
  onboarding: [
    OnboardingItem(
      icon: Icons.groups_rounded,
      title: 'أعضاء وأدوار واضحة',
      body: 'أضف الأعضاء ورتّب أدوار الاستلام لكل شهر.',
    ),
    OnboardingItem(
      icon: Icons.fact_check_rounded,
      title: 'تابع الدفعات',
      body: 'علّم من دفع ومن تأخر في كل دورة.',
    ),
    OnboardingItem(
      icon: Icons.notifications_active_rounded,
      title: 'تذكير يوم الاستلام',
      body: 'ننبهك قبل موعد الجمعية كل شهر.',
    ),
  ],
);
