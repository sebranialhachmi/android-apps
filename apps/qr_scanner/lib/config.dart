import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'ماسح QR والباركود',
  packageName: 'com.bilalapps.qrscanner',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/qr_scanner.md',
  seedColor: Color(0xFF1C7ED6),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.qr_code_scanner_rounded,
  logoAsset: 'assets/logo.png',
  tagline: 'امسح وأنشئ رموز QR بسرعة وأمان',
  onboarding: [
    OnboardingItem(
      icon: Icons.qr_code_scanner_rounded,
      title: 'امسح أي رمز',
      body: 'وجّه الكاميرا نحو رمز QR أو باركود، أو اختر صورة فيها رمز من المعرض.',
    ),
    OnboardingItem(
      icon: Icons.verified_user_rounded,
      title: 'افتح بأمان',
      body: 'نعرض لك الرابط واسم الموقع قبل فتحه، وكلمة مرور الواي فاي لتنسخها بضغطة.',
    ),
    OnboardingItem(
      icon: Icons.qr_code_2_rounded,
      title: 'أنشئ رمزك',
      body: 'رمز لرابط محلك أو شبكة الواي فاي أو رقم هاتفك، وشاركه صورة.',
    ),
  ],
);
