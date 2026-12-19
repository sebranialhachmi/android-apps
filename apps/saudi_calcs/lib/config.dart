import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'حاسبات سعودية',
  packageName: 'com.bilalapps.saudicalc',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/saudi_calcs.md',
  seedColor: Color(0xFF1C7ED6),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer:
      'التطبيق غير تابع لأي جهة حكومية، والنتائج تقديرية للاسترشاد فقط. '
      'تحقق من المبالغ الرسمية في منصات وزارة الموارد البشرية والتأمينات الاجتماعية وهيئة الزكاة والضريبة والجمارك.',
  icon: Icons.calculate_rounded,
  tagline: 'حاسبات يومية تهمك في السعودية',
  onboarding: [
    OnboardingItem(
      icon: Icons.percent_rounded,
      title: 'ضريبة القيمة المضافة',
      body: 'أضف 15% أو استخرجها من المبلغ في لحظة.',
    ),
    OnboardingItem(
      icon: Icons.work_history_rounded,
      title: 'مكافأة نهاية الخدمة',
      body: 'احسب مستحقاتك حسب سنوات الخدمة وسبب الانتهاء.',
    ),
    OnboardingItem(
      icon: Icons.shield_rounded,
      title: 'التأمينات الاجتماعية',
      body: 'اعرف نسبة الاستقطاع ونصيب صاحب العمل من راتبك.',
    ),
  ],
);
