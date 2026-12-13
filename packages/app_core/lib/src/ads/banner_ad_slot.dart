import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ads_service.dart';

/// بانر متكيف بعرض الشاشة، يوضع أسفل الصفحة فقط ولا يغطي أي زر.
///
/// لا يأخذ أي مساحة إلى أن يُحمّل الإعلان فعلًا.
class BannerAdSlot extends StatefulWidget {
  const BannerAdSlot({super.key});

  @override
  State<BannerAdSlot> createState() => _BannerAdSlotState();
}

class _BannerAdSlotState extends State<BannerAdSlot> {
  BannerAd? _ad;
  bool _loaded = false;
  int? _loadedForWidth;

  AdsService get _ads => AdsService.instance;

  @override
  void initState() {
    super.initState();
    _ads.canShowAds.addListener(_onCanShow);
  }

  void _onCanShow() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLoad();
  }

  Future<void> _maybeLoad() async {
    if (!_ads.canShowAds.value) return;
    final width = MediaQuery.sizeOf(context).width.truncate();
    if (_loadedForWidth == width) return;
    _loadedForWidth = width;

    final size =
        await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (size == null || !mounted) return;

    await _ad?.dispose();
    _loaded = false;
    final ad = BannerAd(
      adUnitId: _ads.config.bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
    );
    _ad = ad;
    await ad.load();
  }

  @override
  void dispose() {
    _ads.canShowAds.removeListener(_onCanShow);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_ads.canShowAds.value && _ad == null && _loadedForWidth == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _maybeLoad();
      });
    }
    final ad = _ad;
    if (ad == null || !_loaded) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
