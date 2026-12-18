import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// ألوان الهوية المشتركة لكل التطبيقات: أخضر زمردي وأبيض.
abstract final class Brand {
  static const green = Color(0xFF0E8A5F);
  static const greenDark = Color(0xFF07583D);
  static const greenDeep = Color(0xFF043B29);
  static const greenLight = Color(0xFF2FBF85);
  static const mint = Color(0xFFDDF4E8);
  static const mintSoft = Color(0xFFEEF8F2);
  static const background = Color(0xFFF5FAF7);
  static const line = Color(0xFFDCEBE2);
  static const ink = Color(0xFF12261C);
  static const inkSoft = Color(0xFF5B6E63);
  static const gold = Color(0xFFF2B33D);

  /// تدرج الترويسات والأزرار البارزة.
  static const headerGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF16A06E), green, greenDark],
    stops: [0, .45, 1],
  );

  /// تدرج أغمق لشاشة البداية وبطاقات الملخص.
  static const deepGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF12A472), green, greenDeep],
    stops: [0, .5, 1],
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
  final base = ColorScheme.fromSeed(seedColor: Brand.green);
  final scheme = base.copyWith(
    primary: Brand.green,
    onPrimary: Colors.white,
    primaryContainer: Brand.mint,
    onPrimaryContainer: Brand.greenDeep,
    secondary: Brand.greenLight,
    onSecondary: Colors.white,
    secondaryContainer: Brand.mintSoft,
    onSecondaryContainer: Brand.greenDeep,
    tertiary: Brand.gold,
    surface: Colors.white,
    onSurface: Brand.ink,
    onSurfaceVariant: Brand.inkSoft,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: const Color(0xFFF8FCFA),
    surfaceContainer: Brand.mintSoft,
    surfaceContainerHigh: const Color(0xFFE6F4EC),
    surfaceContainerHighest: const Color(0xFFDDEFE5),
    outline: const Color(0xFFB7CEC1),
    outlineVariant: Brand.line,
    surfaceTint: Colors.transparent,
  );

  final text = ThemeData(brightness: Brightness.light).textTheme.apply(
        fontFamily: Brand.fontFamily,
        bodyColor: Brand.ink,
        displayColor: Brand.ink,
      );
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
  const buttonText = TextStyle(
      fontFamily: Brand.fontFamily, fontWeight: FontWeight.w700, fontSize: 16);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: Brand.fontFamily,
    textTheme: textTheme,
    scaffoldBackgroundColor: Brand.background,
    splashFactory: InkSparkle.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
    }),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Brand.green,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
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
      color: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Brand.line),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: Brand.green,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      prefixIconColor: Brand.green,
      suffixIconColor: Brand.inkSoft,
      labelStyle: const TextStyle(color: Brand.inkSoft),
      floatingLabelStyle: const TextStyle(color: Brand.green, fontWeight: FontWeight.w700),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Brand.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Brand.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Brand.green, width: 1.8),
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
        side: const BorderSide(color: Brand.green, width: 1.4),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Brand.green,
        textStyle: buttonText.copyWith(fontSize: 15),
      ),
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
        side: const WidgetStatePropertyAll(BorderSide(color: Brand.line)),
        backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Brand.green : Colors.white),
        foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : Brand.ink),
        iconColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : Brand.green),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: Brand.mint,
      side: const BorderSide(color: Brand.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: const TextStyle(fontFamily: Brand.fontFamily, color: Brand.ink),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: Brand.line,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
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
    dividerTheme: const DividerThemeData(color: Brand.line, thickness: 1, space: 24),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Brand.green,
      linearTrackColor: Brand.mint,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Brand.green : null),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Brand.mint,
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
    ),
  );
}
