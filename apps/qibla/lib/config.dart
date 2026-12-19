import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'القبلة ومواقيت الصلاة',
  packageName: 'com.bilalapps.qibla',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/qibla.md',
  seedColor: Color(0xFF0C8599),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.explore_rounded,
  logoAsset: 'assets/logo.png',
  tagline: 'اتجاه القبلة وأوقات الصلاة، بلا إنترنت',
  disclaimer: 'الأوقات محسوبة فلكيًا لمدينتك، والبوصلة تتأثر بالمعادن والمغناطيس القريب. قارن مع تقويم بلدك الرسمي، ويمكنك تعديل الأوقات بالدقائق.',
  onboarding: [
    OnboardingItem(
      icon: Icons.explore_rounded,
      title: 'القبلة بدقة',
      body: 'ضع الهاتف مستويًا وأدره حتى يتطابق السهم مع الكعبة. نعرض لك الزاوية والمسافة إلى مكة.',
    ),
    OnboardingItem(
      icon: Icons.access_time_filled_rounded,
      title: 'أوقات مدينتك',
      body: 'أوقات الصلاة اليوم والصلاة القادمة بعدّ تنازلي، وجدول الشهر كاملًا. الحساب على هاتفك بلا إنترنت.',
    ),
    OnboardingItem(
      icon: Icons.notifications_active_rounded,
      title: 'تنبيه الصلاة',
      body: 'اختر الصلوات التي تريد التنبيه لها، ويصلك إشعار عند دخول وقتها.',
    ),
  ],
);
