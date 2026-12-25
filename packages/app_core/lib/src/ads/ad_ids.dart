/// معرّفات Google التجريبية الرسمية للإعلانات.
///
/// تعمل على أي جهاز وتظهر عليها كلمة "Test Ad". لا تجني منها أي ربح،
/// لكنها آمنة أثناء التطوير. لا تضغط أبدًا على إعلاناتك الحقيقية بنفسك.
///
/// عند النشر: ضع معرّفاتك الحقيقية في `lib/config.dart` داخل كل تطبيق،
/// وضع App ID الحقيقي في `android/app/src/main/AndroidManifest.xml`.
class TestAdIds {
  TestAdIds._();

  /// App ID التجريبي (يوضع في AndroidManifest.xml).
  static const appId = 'ca-app-pub-3940256099942544~3347511713';

  /// بانر متكيف تجريبي.
  static const banner = 'ca-app-pub-3940256099942544/9214589741';

  /// إعلان بيني تجريبي.
  static const interstitial = 'ca-app-pub-3940256099942544/1033173712';
}

/// معرّفات الإعلانات الحقيقية في نسخة المتجر.
///
/// نسخة المتجر (AAB) تُبنى بـ `--dart-define=STORE_BUILD=true` ومعها معرّفات AdMob
/// الحقيقية من ملف `store/admob.json` في المستودع. نسخ التجربة (APK) تعرض الإعلانات
/// التجريبية. إن بُنيت نسخة متجر بلا معرّفات حقيقية فلا تعرض أي إعلان أبدًا،
/// حتى لا يصل إعلان تجريبي إلى المتجر.
class StoreAds {
  StoreAds._();

  static const storeBuild = bool.fromEnvironment('STORE_BUILD');
  static const _banner = String.fromEnvironment('ADMOB_BANNER');
  static const _interstitial = String.fromEnvironment('ADMOB_INTERSTITIAL');

  /// هل تُعرض الإعلانات في هذه النسخة؟
  static bool get enabled => !storeBuild || _banner.isNotEmpty;

  static String banner(String fromConfig) => _banner.isNotEmpty ? _banner : fromConfig;
  static String interstitial(String fromConfig) =>
      _interstitial.isNotEmpty ? _interstitial : (storeBuild ? '' : fromConfig);
}
