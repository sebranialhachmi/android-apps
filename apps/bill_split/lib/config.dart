import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'تقسيم الفاتورة',
  packageName: 'com.bilalapps.billsplit',
  privacyPolicyUrl: 'https://example.com/privacy-billsplit.html',
  seedColor: Color(0xFF2F7A5C),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'التطبيق يحسب فقط ولا يحوّل أي أموال. البيانات محفوظة على جهازك.',
  icon: Icons.receipt_long_rounded,
  tagline: 'قسّم المصاريف بالعدل بين الشلة',
  onboarding: [
    OnboardingItem(
      icon: Icons.groups_rounded,
      title: 'أنشئ مجموعة',
      body: 'رحلة، سكن، أو طلعة. أضف الأسماء وابدأ.',
    ),
    OnboardingItem(
      icon: Icons.receipt_long_rounded,
      title: 'سجّل كل مصروف',
      body: 'من دفع وكم، ومين يشترك فيه.',
    ),
    OnboardingItem(
      icon: Icons.handshake_rounded,
      title: 'تسوية بأقل تحويلات',
      body: 'نقولك مين يحوّل لمين وكم، بأقل عدد من التحويلات.',
    ),
  ],
);
