import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'فاتورة الكهرباء',
  packageName: 'com.bilalapps.elecbill',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/elec_bill.md',
  seedColor: Color(0xFF1C7ED6),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'التطبيق غير تابع للشركة السعودية للكهرباء. الحساب تقديري حسب التعرفة المنشورة، وفاتورتك الرسمية هي المرجع.',
  icon: Icons.bolt_rounded,
  tagline: 'اعرف فاتورتك قبل أن تصلك',
  onboarding: [
    OnboardingItem(
      icon: Icons.speed_rounded,
      title: 'من قراءة العداد',
      body: 'اكتب القراءة السابقة والحالية، أو الاستهلاك مباشرة بالكيلوواط.',
    ),
    OnboardingItem(
      icon: Icons.receipt_long_rounded,
      title: 'فاتورة مفصّلة',
      body: 'الشرائح ورسوم العداد وضريبة 15%، لكل أنواع الاشتراك.',
    ),
    OnboardingItem(
      icon: Icons.ac_unit_rounded,
      title: 'قدّر استهلاك أجهزتك',
      body: 'أضف المكيفات والسخانات وغيرها، واعرف كم تكلّفك شهريًا.',
    ),
  ],
);
