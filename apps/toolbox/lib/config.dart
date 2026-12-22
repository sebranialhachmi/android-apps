import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'صندوق الأدوات',
  packageName: 'com.bilalapps.toolbox',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/toolbox.md',
  seedColor: Color(0xFF495057),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.handyman_rounded,
  tagline: 'ميزان ومسطرة وبوصلة وكشاف في جيبك',
  disclaimer: 'القراءات تقريبية وتعتمد على حساسات هاتفك. للأعمال الدقيقة استعمل أدوات القياس الحقيقية.',
  onboarding: [
    OnboardingItem(icon: Icons.straighten_rounded, title: 'ميزان ومسطرة', body: 'ميزان ماء بالدرجات، ومسطرة بالسنتيمتر والإنش تضبطها ببطاقة بنكية.'),
    OnboardingItem(icon: Icons.explore_rounded, title: 'بوصلة', body: 'اتجاه الشمال والدرجة، مع تعويض ميلان الهاتف.'),
    OnboardingItem(icon: Icons.flashlight_on_rounded, title: 'كشاف', body: 'ضوء بضغطة واحدة، وشاشة بيضاء للهواتف بلا فلاش.'),
  ],
);
