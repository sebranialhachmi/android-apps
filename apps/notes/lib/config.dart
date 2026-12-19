import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'مفكرتي',
  packageName: 'com.bilalapps.notes',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/notes.md',
  seedColor: Color(0xFFD6336C),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.sticky_note_2_rounded,
  logoAsset: 'assets/logo.png',
  tagline: 'ملاحظاتك وقوائمك، بسيطة وسريعة',
  onboarding: [
    OnboardingItem(icon: Icons.palette_rounded, title: 'ملاحظات ملوّنة', body: 'اكتب ما يخطر في بالك ولوّن كل ملاحظة لتجدها بسرعة.'),
    OnboardingItem(icon: Icons.checklist_rounded, title: 'قوائم مهام', body: 'قائمة المشتريات أو مهام اليوم، وعلّم ما أنجزته بضغطة.'),
    OnboardingItem(icon: Icons.lock_rounded, title: 'على هاتفك فقط', body: 'بلا حساب ولا إنترنت. ثبّت المهم في الأعلى وابحث في كل ملاحظاتك.'),
  ],
);
