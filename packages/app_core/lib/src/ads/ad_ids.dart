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
