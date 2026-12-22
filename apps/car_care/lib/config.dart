import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  usesCurrency: true,
  appName: 'صيانة السيارة',
  packageName: 'com.bilalapps.carcare',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/car_care.md',
  seedColor: Color(0xFFE8590C),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'المواعيد الافتراضية تقريبية. ارجع لدليل سيارتك وللمواعيد الرسمية للفحص التقني ورخصة السير والتأمين.',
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
      body: 'زيت، فحص تقني، تأمين، رخصة السير، إطارات وغيرها.',
    ),
    OnboardingItem(
      icon: Icons.cloud_sync_rounded,
      title: 'حسابك بالإيميل',
      body: 'أنشئ حسابًا لتبقى سياراتك وسجلّها محفوظة إن غيّرت هاتفك.',
    ),
    OnboardingItem(
      icon: Icons.notifications_active_rounded,
      title: 'تذكير قبل الموعد',
      body: 'ننبهك قبل كل صيانة، وتحتفظ بسجل كامل.',
    ),
  ],
);
