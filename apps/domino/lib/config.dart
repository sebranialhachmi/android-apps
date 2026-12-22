import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'حاسبة الدومينو',
  packageName: 'com.bilalapps.domino',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/domino.md',
  seedColor: Color(0xFFC92A2A),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.casino_rounded,
  logoAsset: 'assets/logo.png',
  tagline: 'سجّل نقاط الدومينو بلا ورقة ولا قلم',
  onboarding: [
    OnboardingItem(
      icon: Icons.groups_rounded,
      title: 'فرق أو أفراد',
      body: 'فريقين، أو لاعبين، أو 3، أو 4. اكتب الأسماء واختر الحد: 50 أو 100 أو 150 أو 200 أو 300.',
    ),
    OnboardingItem(
      icon: Icons.touch_app_rounded,
      title: 'نقاط بضغطة',
      body: 'اختر من فاز بالجولة واكتب نقاطه، أو اضغط على الأحجار الباقية ونحسبها لك.',
    ),
    OnboardingItem(
      icon: Icons.emoji_events_rounded,
      title: 'الفائز والسجل',
      body: 'نعلن الفائز عند الوصول للحد، ونحفظ الصكات السابقة وعدد مرات فوز كل طرف.',
    ),
  ],
);

/// أسود الدومينو لبطاقات النتيجة.
const dominoBlack = Color(0xFF1C1C1E);
