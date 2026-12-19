import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'مقسّم الفرق',
  packageName: 'com.bilalapps.teamsplit',
  privacyPolicyUrl: 'https://github.com/sebranialhachmi/android-apps/blob/main/docs/privacy/team_split.md',
  seedColor: Color(0xFF7048E8),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  icon: Icons.sports_soccer_rounded,
  tagline: 'فرق عادلة بلا زعل',
  onboarding: [
    OnboardingItem(
      icon: Icons.group_add_rounded,
      title: 'أضف اللاعبين مرة واحدة',
      body: 'احفظ أسماء الشلة، وحدّد الحاضرين في كل مباراة.',
    ),
    OnboardingItem(
      icon: Icons.balance_rounded,
      title: 'فرق متوازنة',
      body: 'أعطِ كل لاعب مستواه، ويوزّعهم التطبيق بعدل بين الفرق.',
    ),
    OnboardingItem(
      icon: Icons.share_rounded,
      title: 'شارك التشكيلة',
      body: 'أرسل الفرق في القروب بضغطة، أو أعد التقسيم.',
    ),
  ],
);
