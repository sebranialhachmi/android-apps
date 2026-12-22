import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'محول الوحدات',
  packageName: 'com.bilalapps.units',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/unit_converter.md',
  seedColor: Color(0xFF1971C2),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.straighten_rounded,
  tagline: 'حوّل أي وحدة في ثانية، بلا إنترنت',
  onboarding: [
    OnboardingItem(icon: Icons.category_rounded, title: 'ست فئات', body: 'الطول والوزن والمساحة والحجم والحرارة والسرعة.'),
    OnboardingItem(icon: Icons.landscape_rounded, title: 'وحدات الأرض العربية', body: 'الدونم والفدان والقيراط بجانب الهكتار والمتر المربع.'),
    OnboardingItem(icon: Icons.star_rounded, title: 'مفضلتك', body: 'احفظ التحويلات التي تستعملها كثيرًا وارجع إليها بضغطة.'),
  ],
);
