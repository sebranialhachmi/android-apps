import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'حاسبة البلوت',
  packageName: 'com.bilalapps.baloot',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/baloot.md',
  seedColor: Color(0xFF7048E8),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.style_rounded,
  logoAsset: 'assets/logo.png',
  tagline: 'قيد البلوت بلا ورقة ولا قلم',
  onboarding: [
    OnboardingItem(icon: Icons.groups_rounded, title: 'لنا ولهم', body: 'سمِّ الفريقين وابدأ. نجمع النقاط حتى 152 ونعلن الفائز.'),
    OnboardingItem(icon: Icons.calculate_rounded, title: 'صن وحكم والمشاريع', body: 'اكتب أكلاتك واختر المشاريع، ونحسب الدبل والثري والفور والقهوة والكبوت وخسارة المشتري.'),
    OnboardingItem(icon: Icons.emoji_events_rounded, title: 'الصكات والسجل', body: 'نحفظ كل صكة وعدد مرات فوز كل فريق، وتقدر تتراجع عن آخر جولة.'),
  ],
);

const feltDark = Color(0xFF2B1D5C);
