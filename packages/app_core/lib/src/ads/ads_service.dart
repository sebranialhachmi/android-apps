import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../app_config.dart';
import 'ad_ids.dart';

/// يدير الموافقة على الإعلانات (UMP) وتحميل الإعلانات وعرضها.
///
/// الترتيب المطلوب من Google:
/// 1. نطلب حالة الموافقة ونعرض نموذج الموافقة إن كان مطلوبًا (أوروبا وبريطانيا مثلًا).
/// 2. لا نطلب أي إعلان إلا بعد أن تسمح الموافقة بذلك.
class AdsService {
  AdsService._();
  static final AdsService instance = AdsService._();

  late AppConfig _config;
  bool _started = false;

  /// لاختبارات الواجهة ولقطات المتجر: لا موافقة ولا إعلانات.
  static bool disabled = false;

  /// هل يمكن طلب الإعلانات الآن؟ الواجهة تستمع لهذا المتغير.
  final ValueNotifier<bool> canShowAds = ValueNotifier(false);

  /// هل يجب إظهار زر "خيارات الخصوصية" في الإعدادات؟
  final ValueNotifier<bool> privacyOptionsRequired = ValueNotifier(false);

  InterstitialAd? _interstitial;
  bool _loadingInterstitial = false;
  DateTime? _lastInterstitialAt;
  final DateTime _sessionStart = DateTime.now();

  AppConfig get config => _config;

  /// معرّف البانر المستعمل فعلًا (الحقيقي في نسخة المتجر).
  String get bannerId => StoreAds.banner(_config.bannerAdUnitId);

  /// معرّف الإعلان البيني المستعمل فعلًا.
  String get interstitialId => StoreAds.interstitial(_config.interstitialAdUnitId);

  /// يُستدعى مرة واحدة من [CoreApp] عند تشغيل التطبيق.
  Future<void> start(AppConfig config) async {
    if (_started || disabled) return;
    _started = true;
    _config = config;
    // نسخة متجر بلا معرّفات AdMob حقيقية: لا إعلانات ولا نموذج موافقة.
    if (!StoreAds.enabled) return;

    final params = ConsentRequestParameters();
    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((formError) async {
          await _afterConsent();
        });
      },
      (error) async {
        // إذا فشل طلب الموافقة نستعمل آخر حالة محفوظة.
        await _afterConsent();
      },
    );

    // إذا كانت الموافقة محفوظة من جلسة سابقة نبدأ فورًا دون انتظار.
    await _afterConsent();
  }

  Future<void> _afterConsent() async {
    final status = await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
    privacyOptionsRequired.value = status == PrivacyOptionsRequirementStatus.required;

    if (canShowAds.value) return;
    if (!await ConsentInformation.instance.canRequestAds()) return;

    await MobileAds.instance.initialize();
    canShowAds.value = true;
    _loadInterstitial();
  }

  /// يعرض نموذج خيارات الخصوصية (من صفحة الإعدادات).
  Future<void> showPrivacyOptions() async {
    final done = Completer<void>();
    await ConsentForm.showPrivacyOptionsForm((formError) {
      if (!done.isCompleted) done.complete();
    });
    await done.future;
    await _afterConsent();
  }

  void _loadInterstitial() {
    if (!canShowAds.value || _interstitial != null || _loadingInterstitial || interstitialId.isEmpty) {
      return;
    }
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          _interstitial = ad;
        },
        onAdFailedToLoad: (error) {
          _loadingInterstitial = false;
          _interstitial = null;
        },
      ),
    );
  }

  /// يعرض إعلانًا بينيًا عند نقطة توقف طبيعية فقط (نهاية جولة كاملة، بعد حفظ،
  /// بعد عرض نتيجة). لا يعرضه إذا:
  /// - لم تمض دقيقة على فتح التطبيق.
  /// - لم تمض المدة [AppConfig.interstitialMinGap] على آخر إعلان.
  /// - الإعلان لم يُحمّل بعد.
  ///
  /// يرجع `true` إذا عُرض إعلان.
  bool showInterstitialAtBreak() {
    final now = DateTime.now();
    if (now.difference(_sessionStart) < const Duration(minutes: 1)) {
      _loadInterstitial();
      return false;
    }
    if (_lastInterstitialAt != null && now.difference(_lastInterstitialAt!) < _config.interstitialMinGap) {
      return false;
    }
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return false;
    }
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitial = null;
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _interstitial = null;
        _loadInterstitial();
      },
    );
    _interstitial = null;
    _lastInterstitialAt = now;
    ad.show();
    return true;
  }
}
