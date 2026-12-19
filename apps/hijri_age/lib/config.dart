import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'التاريخ الهجري',
  packageName: 'com.bilalapps.hijriage',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/hijri_age.md',
  seedColor: Color(0xFF0C8599),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'التواريخ محسوبة بتقويم أم القرى، وقد تختلف المناسبات يومًا حسب رؤية الهلال.',
  icon: Icons.calendar_month_rounded,
  tagline: 'التاريخ الهجري والميلادي وعمرك بالضبط',
  onboarding: [
    OnboardingItem(
      icon: Icons.nightlight_round,
      title: 'تاريخ اليوم',
      body: 'الهجري بتقويم أم القرى مع الميلادي، وكم باقي على رمضان والعيد.',
    ),
    OnboardingItem(
      icon: Icons.swap_horiz_rounded,
      title: 'حوّل أي تاريخ',
      body: 'من الميلادي إلى الهجري وبالعكس بضغطة.',
    ),
    OnboardingItem(
      icon: Icons.cake_rounded,
      title: 'احسب عمرك',
      body: 'بالسنوات والشهور والأيام، بالهجري والميلادي، وكم باقي على عيد ميلادك.',
    ),
  ],
);
