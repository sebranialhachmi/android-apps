import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'اشتراكاتي',
  packageName: 'com.bilalapps.subscriptions',
  privacyPolicyUrl: 'https://example.com/privacy-subscriptions.html',
  seedColor: Color(0xFFC62828),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
);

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
  '\$': 'دولار أمريكي',
};
