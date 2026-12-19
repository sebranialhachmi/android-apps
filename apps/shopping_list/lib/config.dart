import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'قائمة المشتريات',
  packageName: 'com.bilalapps.shopping',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/shopping_list.md',
  seedColor: Color(0xFFD6336C),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.shopping_cart_rounded,
  tagline: 'لا تنسَ شيئًا في السوق',
  onboarding: [
    OnboardingItem(
      icon: Icons.playlist_add_rounded,
      title: 'قوائم لكل مشوار',
      body: 'مقاضي البيت، رمضان، المدرسة… كل قائمة لحالها.',
    ),
    OnboardingItem(
      icon: Icons.check_circle_rounded,
      title: 'علّم ما اشتريته',
      body: 'اضغط على الغرض لما تحطه في العربة، ويبقى الباقي واضح.',
    ),
    OnboardingItem(
      icon: Icons.share_rounded,
      title: 'أرسلها لأهلك',
      body: 'شارك القائمة واتساب بضغطة، مع الكميات والمجموع.',
    ),
  ],
);
