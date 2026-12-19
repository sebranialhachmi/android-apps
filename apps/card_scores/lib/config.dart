import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

/// كل ما تغيّره قبل النشر موجود هنا (وفي AndroidManifest.xml لمعرّف AdMob).
const appConfig = AppConfig(
  appName: 'حاسبة الصكة',
  packageName: 'com.bilalapps.cardscores',
  // ارفع ملف privacy-policy.html على موقعك وضع رابطه هنا.
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/card_scores.md',
  seedColor: Color(0xFF7048E8),
  // ضع معرّفات وحداتك من AdMob هنا (احذف TestAdIds):
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.style_rounded,
  tagline: 'احسب صكتك بدون ورقة وقلم',
  onboarding: [
    OnboardingItem(
      icon: Icons.style_rounded,
      title: 'كل ألعاب الورق في مكان واحد',
      body: 'بلوت، كوت، هاند، طرنيب ودومينو. اختر اللعبة وابدأ الصكة في ثوانٍ.',
    ),
    OnboardingItem(
      icon: Icons.add_task_rounded,
      title: 'سجّل النقاط بلمسة',
      body: 'أدخل نقاط كل جولة، والحاسبة تجمع وتعرف الفائز تلقائيًا.',
    ),
    OnboardingItem(
      icon: Icons.history_rounded,
      title: 'صكاتك محفوظة',
      body: 'ارجع لأي صكة سابقة وشاركها مع الشلة متى ما تبي.',
    ),
  ],
);
