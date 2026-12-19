import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'كم باقي',
  packageName: 'com.bilalapps.countdown',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/countdown_days.md',
  seedColor: Color(0xFFD6336C),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer:
      'التواريخ الهجرية محسوبة بتقويم أم القرى، وقد تختلف يومًا عن الإعلان الرسمي برؤية الهلال.',
  icon: Icons.hourglass_bottom_rounded,
  tagline: 'عدّ تنازلي لأيامك المهمة',
  onboarding: [
    OnboardingItem(
      icon: Icons.event_available_rounded,
      title: 'كل مناسبة لها عدّاد',
      body: 'رمضان، العيد، الراتب، الإجازة أو أي موعد يهمك.',
    ),
    OnboardingItem(
      icon: Icons.dark_mode_rounded,
      title: 'هجري وميلادي',
      body: 'أضف موعدك بالتاريخ الهجري أو الميلادي كما تحب.',
    ),
    OnboardingItem(
      icon: Icons.notifications_active_rounded,
      title: 'ما يفوتك شيء',
      body: 'تذكير قبل الموعد، وعداد على الشاشة الرئيسية.',
    ),
  ],
);

const eventIcons = <IconData>[
  Icons.event,
  Icons.nightlight_round,
  Icons.celebration,
  Icons.mosque,
  Icons.payments,
  Icons.flag,
  Icons.flight_takeoff,
  Icons.favorite,
  Icons.school,
  Icons.cake,
  Icons.beach_access,
  Icons.work,
];
