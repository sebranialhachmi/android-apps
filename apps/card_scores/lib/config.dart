import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

/// كل ما تغيّره قبل النشر موجود هنا (وفي AndroidManifest.xml لمعرّف AdMob).
const appConfig = AppConfig(
  appName: 'حاسبة الصكة',
  packageName: 'com.bilalapps.cardscores',
  // ارفع ملف privacy-policy.html على موقعك وضع رابطه هنا.
  privacyPolicyUrl: 'https://example.com/privacy-card-scores.html',
  seedColor: Color(0xFF1B5E20),
  // ضع معرّفات وحداتك من AdMob هنا (احذف TestAdIds):
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
);
