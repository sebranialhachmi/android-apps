import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'عجلة القرعة',
  packageName: 'com.bilalapps.luckywheel',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/lucky_wheel.md',
  seedColor: Color(0xFF7048E8),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'العجلة للتسلية واتخاذ القرارات البسيطة فقط، ولا تُستعمل في المراهنات أو القمار.',
  icon: Icons.shuffle_rounded,
  tagline: 'قرّر بلفّة واحدة',
  onboarding: [
    OnboardingItem(
      icon: Icons.donut_large_rounded,
      title: 'لفّ العجلة',
      body: 'مين يدفع الحساب؟ وش نتغدى؟ اترك العجلة تقرر بعدل.',
    ),
    OnboardingItem(
      icon: Icons.edit_note_rounded,
      title: 'قوائمك الخاصة',
      body: 'اكتب الأسماء أو الخيارات، واحفظ أكثر من قائمة.',
    ),
    OnboardingItem(
      icon: Icons.emoji_events_rounded,
      title: 'قرعة بعدة فائزين',
      body: 'اسحب فائزًا أو أكثر، ورتّب الأسماء عشوائيًا وشارك النتيجة.',
    ),
  ],
);
