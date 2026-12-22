import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'عداد الركعات',
  packageName: 'com.bilalapps.rakat',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/rakat_counter.md',
  seedColor: Color(0xFF087F5B),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.self_improvement_rounded,
  tagline: 'لا تسهُ عن عدد الركعات',
  disclaimer: 'العداد يساعد على التذكر فقط. عند الشك في الصلاة اتبع ما تعلمته من أحكام سجود السهو.',
  onboarding: [
    OnboardingItem(icon: Icons.mosque_rounded, title: 'اختر الصلاة', body: 'الفجر والظهر والعصر والمغرب والعشاء والسنن والوتر.'),
    OnboardingItem(icon: Icons.touch_app_rounded, title: 'المس الشاشة عند كل سجدة', body: 'ضع الهاتف أمامك على السجادة، والشاشة كلها زر كبير. كل سجدتين ركعة.'),
    OnboardingItem(icon: Icons.vibration_rounded, title: 'اهتزاز يخبرك', body: 'يهتز عند كل ركعة، ويخبرك بالتشهد الأول ونهاية الصلاة، والشاشة لا تنطفئ.'),
  ],
);
