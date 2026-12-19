import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'الحصّالة',
  packageName: 'com.bilalapps.savings',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/savings_goals.md',
  seedColor: Color(0xFF0E8A5F),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'التطبيق لتتبّع مدخراتك على جهازك فقط، ولا ينقل أي أموال ولا يتصل بحسابك البنكي.',
  icon: Icons.savings_rounded,
  tagline: 'كل ريال يقرّبك من هدفك',
  onboarding: [
    OnboardingItem(
      icon: Icons.flag_rounded,
      title: 'حدّد هدفك',
      body: 'سيارة، سفر، زواج، جوال جديد… اكتب المبلغ والموعد.',
    ),
    OnboardingItem(
      icon: Icons.add_card_rounded,
      title: 'سجّل ما تدّخره',
      body: 'أضف كل مبلغ تحطه في الحصّالة، وشوف تقدّمك يكبر.',
    ),
    OnboardingItem(
      icon: Icons.insights_rounded,
      title: 'كم أدّخر كل شهر؟',
      body: 'يحسب لك المبلغ الشهري والأسبوعي اللازم للوصول في الموعد.',
    ),
  ],
);
