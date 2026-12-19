import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'تكلفة الوقود',
  packageName: 'com.bilalapps.fueltrip',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/fuel_trip.md',
  seedColor: Color(0xFFE8590C),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer: 'الأسعار والمسافات تقريبية ويمكنك تعديلها. راجع سعر الوقود المعلن في محطتك.',
  icon: Icons.local_gas_station_rounded,
  tagline: 'كم تكلّفك المشوار؟',
  onboarding: [
    OnboardingItem(
      icon: Icons.route_rounded,
      title: 'تكلفة الرحلة',
      body: 'المسافة واستهلاك سيارتك ونوع البنزين، وتعرف التكلفة فورًا.',
    ),
    OnboardingItem(
      icon: Icons.groups_rounded,
      title: 'تقسيمها على الركاب',
      body: 'ذهاب وعودة، وكم يدفع كل واحد من الشلة.',
    ),
    OnboardingItem(
      icon: Icons.local_gas_station_rounded,
      title: 'سجل التعبئة',
      body: 'سجّل كل تعبئة واعرف استهلاك سيارتك الحقيقي ومصروفك الشهري.',
    ),
  ],
);
