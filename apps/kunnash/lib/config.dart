import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'كنّاش',
  appNameEn: 'Kunnash',
  packageName: 'com.bilalapps.kunnash',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/kunnash.md',
  seedColor: Color(0xFF2F7A5C),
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
const supabaseUrl = 'https://ypdnvnhxasormgujzdmb.supabase.co';
// مفتاح عام مخصص للتطبيقات (publishable)، وقواعد قاعدة البيانات هي التي تحمي البيانات.
const supabaseAnonKey = 'sb_publishable_rOE4u8Rm7rLy0HiSf8Wvqw_op-H33pC';
bool get cloudEnabled => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
