import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'إمساكية رمضان',
  packageName: 'com.bilalapps.imsakiya',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/imsakiya.md',
  seedColor: Color(0xFF364FC7),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.nightlight_round,
  logoAsset: 'assets/logo.png',
  tagline: 'إمساكية رمضان 1448 لمدينتك، بلا إنترنت',
  disclaimer: 'الأوقات محسوبة فلكيًا لمدينتك. قارنها مع الإمساكية الرسمية في بلدك، ويمكنك تعديلها بالدقائق من الإعدادات.',
  onboarding: [
    OnboardingItem(
      icon: Icons.location_city_rounded,
      title: 'مدينتك أو موقعك',
      body: 'اختر بلدك ومدينتك من القائمة، أو استعمل موقعك الحالي. كل الحساب يتم على هاتفك بلا إنترنت.',
    ),
    OnboardingItem(
      icon: Icons.timer_rounded,
      title: 'كم بقي على الإفطار؟',
      body: 'عدّ تنازلي للإمساك والإفطار، والإمساكية كاملة لثلاثين يومًا تشاركها مع أهلك.',
    ),
    OnboardingItem(
      icon: Icons.menu_book_rounded,
      title: 'ختمتك وأدعيتك',
      body: 'تابع ختمة القرآن جزءًا جزءًا، واقرأ أدعية رمضان الثابتة مع مصدرها.',
    ),
  ],
);

/// ذهبي الفوانيس.
const lanternGold = Color(0xFFFFC857);
