import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  usesCurrency: true,
  appName: 'حاسبة التمويل',
  packageName: 'com.bilalapps.loancalc',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/loan_calc.md',
  seedColor: Color(0xFF2F7A5C),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'الحساب تقديري للمقارنة فقط وليس عرضًا من أي بنك أو جهة تمويل. اطلب عرض السعر الرسمي من جهة التمويل قبل التوقيع.',
  icon: Icons.account_balance_rounded,
  tagline: 'اعرف قسطك قبل البنك',
  onboarding: [
    OnboardingItem(
      icon: Icons.calculate_rounded,
      title: 'القسط الشهري',
      body: 'اكتب مبلغ التمويل والنسبة والمدة، واعرف القسط وإجمالي الأرباح.',
    ),
    OnboardingItem(
      icon: Icons.percent_rounded,
      title: 'النسبة الثابتة والفعلية',
      body: 'قارن النسبة الثابتة التي يعلنها البنك بالنسبة السنوية الفعلية.',
    ),
    OnboardingItem(
      icon: Icons.account_balance_wallet_rounded,
      title: 'كم أقدر أتموّل؟',
      body: 'من راتبك والتزاماتك، اعرف أقصى قسط وأقصى مبلغ تقريبي.',
    ),
  ],
);
