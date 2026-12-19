import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'اشتراكاتي',
  packageName: 'com.bilalapps.subscriptions',
  privacyPolicyUrl: 'https://example.com/privacy-subscriptions.html',
  seedColor: Color(0xFF0E8A5F),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.subscriptions_rounded,
  tagline: 'اعرف وين تروح فلوسك كل شهر',
  onboarding: [
    OnboardingItem(
      icon: Icons.subscriptions_rounded,
      title: 'كل اشتراكاتك في قائمة',
      body: 'نتفلكس، شاهد، الجوال، النادي... وكم تدفع عليها شهريًا.',
    ),
    OnboardingItem(
      icon: Icons.notifications_active_rounded,
      title: 'تذكير قبل التجديد',
      body: 'ننبهك قبل الخصم بأيام، فتلغي اللي ما تحتاجه.',
    ),
    OnboardingItem(
      icon: Icons.savings_rounded,
      title: 'وفّر بسهولة',
      body: 'شوف إجمالي الشهر والسنة، واعرف وين توفّر.',
    ),
  ],
);

const currencies = <String, String>{
  'ر.س': 'ريال سعودي',
  'د.إ': 'درهم إماراتي',
  'د.ك': 'دينار كويتي',
  'ر.ق': 'ريال قطري',
  'د.ب': 'دينار بحريني',
  'ر.ع': 'ريال عماني',
  'د.أ': 'دينار أردني',
  'ج.م': 'جنيه مصري',
  'د.ج': 'دينار جزائري',
  'د.م': 'درهم مغربي',
  '\$': 'دولار أمريكي',
};
