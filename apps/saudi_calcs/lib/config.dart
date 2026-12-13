import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'حاسبات سعودية',
  packageName: 'com.bilalapps.saudicalc',
  privacyPolicyUrl: 'https://example.com/privacy-saudi-calcs.html',
  seedColor: Color(0xFF00695C),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer:
      'التطبيق غير تابع لأي جهة حكومية، والنتائج تقديرية للاسترشاد فقط. '
      'تحقق من المبالغ الرسمية في منصات وزارة الموارد البشرية والتأمينات الاجتماعية وهيئة الزكاة والضريبة والجمارك.',
);
