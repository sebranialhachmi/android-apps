import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'صيانة السيارة',
  packageName: 'com.bilalapps.carcare',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/car_care.md',
  seedColor: Color(0xFFE8590C),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'المواعيد الافتراضية تقريبية. ارجع لدليل سيارتك وللمواعيد الرسمية للفحص والاستمارة والتأمين.',
  icon: Icons.car_repair_rounded,
  tagline: 'صيانة سيارتك في موعدها',
  onboarding: [
    OnboardingItem(
      icon: Icons.directions_car_rounded,
      title: 'سياراتك في مكان واحد',
      body: 'أضف سيارتك وعدّاد الكيلومترات.',
    ),
    OnboardingItem(
      icon: Icons.oil_barrel_rounded,
      title: 'مواعيد الصيانة',
      body: 'زيت، فحص دوري، تأمين، استمارة، إطارات وغيرها.',
    ),
    OnboardingItem(
      icon: Icons.notifications_active_rounded,
      title: 'تذكير قبل الموعد',
      body: 'ننبهك قبل كل صيانة، وتحتفظ بسجل كامل.',
    ),
  ],
);
