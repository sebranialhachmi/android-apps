import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'ads/ads_service.dart';
import 'app_config.dart';
import 'brand.dart';
import 'intro.dart';
import 'lang.dart';
import 'prefs.dart';

/// غلاف التطبيق: عربي من اليمين لليسار، وتصميم أخضر وأبيض، وشاشة بداية وترحيب، وتشغيل الإعلانات.
class CoreApp extends StatefulWidget {
  const CoreApp({super.key, required this.config, required this.home, this.navigatorKey});

  final AppConfig config;
  final Widget home;
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  State<CoreApp> createState() => _CoreAppState();
}

class _CoreAppState extends State<CoreApp> with WidgetsBindingObserver {
  late bool _dark = CorePrefs.isDark;

  @override
  void initState() {
    super.initState();
    Brand.use(widget.config.seedColor, dark: _dark);
    WidgetsBinding.instance.addObserver(this);
    CorePrefs.theme.addListener(_applyTheme);
    CorePrefs.load(applyCurrency: widget.config.usesCurrency).then((_) {
      if (!mounted) return;
      _applyTheme();
      setState(() {});
    });
    // نبدأ الموافقة والإعلانات بعد أول إطار حتى لا يتأخر ظهور التطبيق.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AdsService.instance.start(widget.config);
    });
  }

  void _applyTheme() {
    final d = CorePrefs.isDark;
    if (d == _dark) return;
    Brand.use(widget.config.seedColor, dark: d);
    if (mounted) setState(() => _dark = d);
  }

  @override
  void didChangePlatformBrightness() => _applyTheme();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    CorePrefs.theme.removeListener(_applyTheme);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: CoreLang.code,
      builder: (context, lang, _) => MaterialApp(
        // يتغير المفتاح مع المظهر، فتُبنى الشاشات من جديد بالألوان الجديدة.
        key: ValueKey('theme-$_dark'),
        title: widget.config.name,
        debugShowCheckedModeBanner: false,
        navigatorKey: widget.navigatorKey,
        locale: Locale(lang),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: buildBrandTheme(),
        themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
        darkTheme: buildBrandTheme(),
        home: AppEntry(config: widget.config, home: widget.home),
      ),
    );
  }
}
