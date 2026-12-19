import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'حاسبة الإستيميشن',
  packageName: 'com.bilalapps.estimation',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/estimation_calc.md',
  seedColor: Color(0xFF7048E8),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'الحساب حسب قواعد الإستيميشن الشائعة. قد تختلف قواعد جلستكم في بعض التفاصيل.',
  icon: Icons.emoji_events_rounded,
  tagline: 'حاسبة نقاط الإستيميشن',
  onboarding: [
    OnboardingItem(
      icon: Icons.groups_rounded,
      title: 'أربعة لاعبين',
      body: 'اكتب الأسماء وعدد الجولات، ونبدأ.',
    ),
    OnboardingItem(
      icon: Icons.style_rounded,
      title: 'الطلب والأكلات',
      body: 'سجّل طلب كل لاعب وكم أكل، ونتحقق من القواعد.',
    ),
    OnboardingItem(
      icon: Icons.emoji_events_rounded,
      title: 'النقاط تلقائيًا',
      body: 'الحاسبة تطبّق القواعد وتعرض الترتيب بعد كل جولة.',
    ),
  ],
);
