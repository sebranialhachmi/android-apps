import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// ألوان الهوية المشتركة. اللون الأساسي يتغير حسب التطبيق (Brand.use)، والباقي يُشتق منه.
abstract final class Brand {
  static const defaultSeed = Color(0xFF2F7A5C);

  static _Palette _p = _Palette.green;

  /// الوضع الداكن مفعّل.
  static bool isDark = false;

  /// يضبط ألوان التطبيق من لونه الأساسي، فاتحة أو داكنة. يُستدعى من CoreApp.
  static void use(Color seed, {bool dark = false}) {
    isDark = dark;
    _p = !dark && seed.toARGB32() == defaultSeed.toARGB32() ? _Palette.green : _Palette.from(seed, dark: dark);
  }

  static Color get green => _p.primary;
  static Color get greenDark => _p.dark;
  static Color get greenDeep => _p.deep;
  static Color get greenLight => _p.light;
  static Color get mint => _p.mint;
  static Color get mintSoft => _p.mintSoft;
  static Color get background => _p.background;
  static Color get line => _p.line;
  static Color get ink => isDark ? const Color(0xFFE9EFEC) : const Color(0xFF14201B);
  static Color get inkSoft => isDark ? const Color(0xFFB4C0BA) : const Color(0xFF5E6A65);

  /// لون الكتابة فوق الخلفيات الفاتحة بلون التطبيق (mint): داكن في الفاتح، فاتح في الداكن.
  static Color get onMint => isDark ? Color.lerp(_p.primary, Colors.white, .7)! : _p.deep;

  /// لون البطاقات والحقول والقوائم (أبيض في الفاتح).
  static Color get surface => _p.surface;
  static const gold = Color(0xFFF2B33D);

  /// تدرج الترويسات والأزرار البارزة.
  static LinearGradient get headerGradient => LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [_p.headerTop, green, greenDark],
    stops: const [0, .45, 1],
  );

  /// تدرج أغمق لشاشة البداية وبطاقات الملخص.
  static LinearGradient get deepGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [_p.deepTop, green, greenDeep],
    stops: const [0, .5, 1],
  );

  /// تدرج بلون آخر (لفئات داخل التطبيق مثلًا).
  static LinearGradient gradientOf(Color c) => LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color.lerp(c, Colors.white, .12)!, c, Color.lerp(c, Colors.black, .35)!],
    stops: const [0, .45, 1],
  );

  static const fontFamily = 'packages/app_core/Tajawal';

  static List<BoxShadow> softShadow([double strength = 1]) => [
    BoxShadow(
      color: green.withValues(alpha: .10 * strength),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: .03 * strength),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];
}

/// الثيم الموحد: أبيض مع لمسات خضراء، زوايا دائرية، وخط Tajawal.
ThemeData buildBrandTheme() {
  final base = ColorScheme.fromSeed(seedColor: Brand.green, brightness: Brand.isDark ? Brightness.dark : Brightness.light);
  final scheme = base.copyWith(
    primary: Brand.green,
    onPrimary: Colors.white,
    primaryContainer: Brand.mint,
    onPrimaryContainer: Brand.onMint,
    secondary: Brand.greenLight,
    onSecondary: Colors.white,
    secondaryContainer: Brand.mintSoft,
    onSecondaryContainer: Brand.onMint,
    tertiary: Brand.gold,
    surface: Brand.surface,
    onSurface: Brand.ink,
    onSurfaceVariant: Brand.inkSoft,
    surfaceContainerLowest: Brand.surface,
    surfaceContainerLow: Brand.isDark ? Color.lerp(Brand.surface, Colors.white, .03)! : const Color(0xFFF8FCFA),
    surfaceContainer: Brand.mintSoft,
    surfaceContainerHigh: Brand.isDark ? Color.lerp(Brand.surface, Colors.white, .07)! : const Color(0xFFE6F4EC),
    surfaceContainerHighest: Brand.isDark ? Color.lerp(Brand.surface, Colors.white, .1)! : const Color(0xFFDDEFE5),
    outline: Brand.isDark ? const Color(0xFF4A5751) : const Color(0xFFB7CEC1),
    outlineVariant: Brand.line,
    surfaceTint: Colors.transparent,
  );

  final text = ThemeData(
    brightness: Brand.isDark ? Brightness.dark : Brightness.light,
  ).textTheme.apply(fontFamily: Brand.fontFamily, bodyColor: Brand.ink, displayColor: Brand.ink);
  final textTheme = text.copyWith(
    titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
    headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
    displaySmall: text.displaySmall?.copyWith(fontWeight: FontWeight.w800),
  );

  final rounded16 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  const buttonText = TextStyle(fontFamily: Brand.fontFamily, fontWeight: FontWeight.w700, fontSize: 16);

  return ThemeData(
    useMaterial3: true,
    brightness: Brand.isDark ? Brightness.dark : Brightness.light,
    colorScheme: scheme,
    fontFamily: Brand.fontFamily,
    textTheme: textTheme,
    scaffoldBackgroundColor: Brand.background,
    splashFactory: InkSparkle.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Brand.green,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Brand.surface, systemNavigationBarIconBrightness: Brand.isDark ? Brightness.light : Brightness.dark),
      titleTextStyle: textTheme.titleLarge?.copyWith(color: Colors.white, fontSize: 20),
      iconTheme: const IconThemeData(color: Colors.white),
      actionsIconTheme: const IconThemeData(color: Colors.white),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: Colors.white,
      unselectedLabelColor: Colors.white.withValues(alpha: .72),
      indicatorColor: Colors.white,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: Colors.transparent,
      labelStyle: buttonText.copyWith(fontSize: 15),
      unselectedLabelStyle: buttonText.copyWith(fontSize: 15, fontWeight: FontWeight.w500),
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      color: Brand.surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Brand.line),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: Brand.green,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Brand.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      prefixIconColor: Brand.green,
      suffixIconColor: Brand.inkSoft,
      labelStyle: TextStyle(color: Brand.inkSoft),
      floatingLabelStyle: TextStyle(color: Brand.green, fontWeight: FontWeight.w700),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Brand.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Brand.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Brand.green, width: 1.8),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: rounded16,
        textStyle: buttonText,
        backgroundColor: Brand.green,
        foregroundColor: Colors.white,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: rounded16,
        textStyle: buttonText,
        elevation: 0,
        backgroundColor: Brand.mint,
        foregroundColor: Brand.greenDeep,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: rounded16,
        textStyle: buttonText,
        foregroundColor: Brand.green,
        side: BorderSide(color: Brand.green, width: 1.4),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: Brand.green, textStyle: buttonText.copyWith(fontSize: 15)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Brand.green,
      foregroundColor: Colors.white,
      elevation: 4,
      highlightElevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      extendedTextStyle: buttonText,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(rounded16),
        textStyle: const WidgetStatePropertyAll(buttonText),
        side: WidgetStatePropertyAll(BorderSide(color: Brand.line)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Brand.green : Brand.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : Brand.ink,
        ),
        iconColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : Brand.green,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Brand.surface,
      selectedColor: Brand.mint,
      side: BorderSide(color: Brand.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: TextStyle(fontFamily: Brand.fontFamily, color: Brand.ink),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: Brand.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: Brand.line,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Brand.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 20),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Brand.greenDeep,
      contentTextStyle: const TextStyle(fontFamily: Brand.fontFamily, color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: DividerThemeData(color: Brand.line, thickness: 1, space: 24),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: Brand.green, linearTrackColor: Brand.mint),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Brand.green : null),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Brand.surface,
      indicatorColor: Brand.mint,
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
    ),
  );
}

class _Palette {
  const _Palette({
    required this.primary,
    required this.dark,
    required this.deep,
    required this.light,
    required this.mint,
    required this.mintSoft,
    required this.background,
    required this.line,
    required this.headerTop,
    required this.deepTop,
    this.surface = Colors.white,
  });

  final Color primary, dark, deep, light, mint, mintSoft, background, line, headerTop, deepTop, surface;

  /// أخضر هادئ (أقل سطوعًا من الأول): مريح للعين في الاستعمال اليومي.
  static const green = _Palette(
    primary: Color(0xFF2F7A5C),
    dark: Color(0xFF1F5943),
    deep: Color(0xFF143C2D),
    light: Color(0xFF5E9E82),
    mint: Color(0xFFE2EEE7),
    mintSoft: Color(0xFFF0F6F2),
    background: Color(0xFFF6F9F7),
    line: Color(0xFFDDE8E1),
    headerTop: Color(0xFF3B8768),
    deepTop: Color(0xFF3A8667),
  );

  factory _Palette.from(Color c, {bool dark = false}) {
    Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;
    const w = Colors.white, k = Colors.black;
    if (dark) {
      // الوضع الداكن: خلفيات داكنة فيها لمسة من لون التطبيق، واللون الأساسي أفتح قليلًا ليُقرأ.
      const base = Color(0xFF0F1412), card = Color(0xFF1A201D);
      // اللون الأساسي أفتح بوضوح ليُقرأ على الخلفية الداكنة.
      final p = mix(c, w, .28);
      return _Palette(
        primary: p,
        dark: mix(c, k, .25),
        deep: mix(c, k, .5),
        light: mix(c, w, .45),
        mint: mix(card, c, .28),
        mintSoft: mix(card, c, .14),
        background: mix(base, c, .05),
        line: mix(const Color(0xFF2B3430), c, .14),
        headerTop: mix(c, k, .02),
        deepTop: mix(c, k, .05),
        surface: mix(card, c, .05),
      );
    }
    return _Palette(
      primary: c,
      dark: mix(c, k, .36),
      deep: mix(c, k, .58),
      light: mix(c, w, .22),
      mint: mix(w, c, .15),
      mintSoft: mix(w, c, .07),
      background: mix(w, c, .035),
      line: mix(const Color(0xFFF1F1F1), c, .12),
      headerTop: mix(c, w, .1),
      deepTop: mix(c, w, .12),
    );
  }
}
