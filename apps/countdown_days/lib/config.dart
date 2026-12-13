import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const appConfig = AppConfig(
  appName: 'كم باقي',
  packageName: 'com.bilalapps.countdown',
  privacyPolicyUrl: 'https://example.com/privacy-countdown.html',
  seedColor: Color(0xFF6A1B9A),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
  disclaimer:
      'التواريخ الهجرية محسوبة بتقويم أم القرى، وقد تختلف يومًا عن الإعلان الرسمي برؤية الهلال.',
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
