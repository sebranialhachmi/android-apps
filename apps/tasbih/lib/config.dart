import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'المسبحة',
  packageName: 'com.bilalapps.tasbih',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/tasbih.md',
  seedColor: Color(0xFF0C8599),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.fingerprint_rounded,
  tagline: 'ألا بذكر الله تطمئن القلوب',
  onboarding: [
    OnboardingItem(
      icon: Icons.touch_app_rounded,
      title: 'اضغط في أي مكان',
      body: 'دائرة كبيرة تعدّ مع كل ضغطة، مع اهتزاز خفيف تحسّه بدون ما تنظر.',
    ),
    OnboardingItem(
      icon: Icons.flag_circle_rounded,
      title: 'حدّد هدفك',
      body: '33 أو 100 أو أي عدد تختاره، وينبّهك لما تكمل.',
    ),
    OnboardingItem(
      icon: Icons.bar_chart_rounded,
      title: 'إحصاء يومي',
      body: 'تعرف كم ذكرت اليوم وخلال الأسبوع، وكل شيء محفوظ على جهازك.',
    ),
  ],
);
