import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'كنّاش',
  appNameEn: 'Kunnash',
  packageName: 'com.bilalapps.kunnash',
  privacyPolicyUrl: 'https://example.com/privacy-kunnash.html',
  seedColor: Color(0xFF0E8A5F),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.account_balance_wallet_rounded,
  logoAsset: 'assets/logo.png',
  tagline: 'مصروفك وديونك واشتراكاتك في مكان واحد',
  taglineEn: 'Your spending, debts and subscriptions in one place',
  disclaimer: 'كنّاش دفتر لتنظيم مالك على جهازك فقط، ولا يتصل بأي بنك ولا ينقل أي أموال.',
  disclaimerEn: 'Kunnash is a notebook for your money on your phone only. It does not connect to any bank or move any money.',
);

/// خادم الحسابات (Supabase). المفتاح العام آمن للتطبيق، والحماية في قواعد قاعدة البيانات.
/// إذا تُرك فارغًا يعمل التطبيق بلا حسابات.
const supabaseUrl = '';
const supabaseAnonKey = '';
bool get cloudEnabled => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
