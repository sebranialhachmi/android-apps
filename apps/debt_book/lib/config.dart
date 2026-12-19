import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'دفتر الديون',
  packageName: 'com.bilalapps.debtbook',
  privacyPolicyUrl: 'https://example.com/privacy-debt-book.html',
  seedColor: Color(0xFF0E8A5F),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.account_balance_wallet_rounded,
  tagline: 'لك وعليك، مرتبة وواضحة',
  onboarding: [
    OnboardingItem(
      icon: Icons.account_balance_wallet_rounded,
      title: 'دفترك في جيبك',
      body: 'سجّل ما لك عند الناس وما عليك لهم، لكل شخص صفحته.',
    ),
    OnboardingItem(
      icon: Icons.sync_alt_rounded,
      title: 'الحساب يتحدث وحده',
      body: 'كل دفعة أو سداد يغيّر الرصيد مباشرة، بدون حسابات يدوية.',
    ),
    OnboardingItem(
      icon: Icons.share_rounded,
      title: 'ذكّر بلطف',
      body: 'شارك كشف الحساب برسالة واضحة مع صاحبك.',
    ),
  ],
);

/// العملات المتاحة. الافتراضية الريال السعودي.
const currencies = <String, String>{
  'ر.س': 'ريال سعودي',
  'د.إ': 'درهم إماراتي',
  'د.ك': 'دينار كويتي',
  'ر.ق': 'ريال قطري',
  'د.ب': 'دينار بحريني',
  'ر.ع': 'ريال عماني',
  'د.أ': 'دينار أردني',
  'ج.م': 'جنيه مصري',
  'د.ج': 'دينار جزائري',
  'د.م': 'درهم مغربي',
};
