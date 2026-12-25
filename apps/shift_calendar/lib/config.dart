import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'تقويم الدوام',
  packageName: 'com.bilalapps.shifts',
  privacyPolicyUrl: 'https://sebranialhachmi.github.io/privacy/shift_calendar.html',
  seedColor: Color(0xFF5F3DC4),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.calendar_month_rounded,
  tagline: 'اعرف دوامك وراحتك لأشهر قادمة',
  onboarding: [
    OnboardingItem(icon: Icons.repeat_rounded, title: 'نمط دوامك', body: '4 دوام و4 راحة، أو نهار وليل، أو أي نمط تكوّنه بنفسك.'),
    OnboardingItem(icon: Icons.calendar_month_rounded, title: 'شهرك بالألوان', body: 'ترى أيام الدوام والراحة، وتغيّر أي يوم لإجازة أو مبادلة.'),
    OnboardingItem(icon: Icons.widgets_rounded, title: 'تذكير وودجت', body: 'تذكير قبل الدوام، وودجت على الشاشة الرئيسية يعرض اليوم والأيام القادمة.'),
  ],
);
