import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'دفتر الديون',
  packageName: 'com.bilalapps.debtbook',
  privacyPolicyUrl: 'https://example.com/privacy-debt-book.html',
  seedColor: Color(0xFF0D47A1),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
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
