import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  usesCurrency: true,
  appName: 'حاسبة الخصم',
  packageName: 'com.bilalapps.discount',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/discount_calc.md',
  seedColor: Color(0xFFE8590C),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.percent_rounded,
  tagline: 'كم ستدفع بعد التخفيض؟',
  onboarding: [
    OnboardingItem(icon: Icons.sell_rounded, title: 'السعر بعد الخصم', body: 'اكتب السعر والنسبة، وخصمًا إضافيًا إن وُجد، وكم وفّرت.'),
    OnboardingItem(icon: Icons.receipt_long_rounded, title: 'مع الضريبة', body: 'أضف نسبة الضريبة في بلدك لترى المبلغ النهائي.'),
    OnboardingItem(icon: Icons.percent_rounded, title: 'كل حسابات النسبة', body: 'نسبة من عدد، وكم بالمئة، والزيادة والنقص.'),
  ],
);
