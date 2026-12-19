import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'ads/ads_service.dart';
import 'app_config.dart';
import 'brand.dart';
import 'intro.dart';
import 'lang.dart';

/// غلاف التطبيق: عربي من اليمين لليسار، وتصميم أخضر وأبيض، وشاشة بداية وترحيب، وتشغيل الإعلانات.
class CoreApp extends StatefulWidget {
  const CoreApp({super.key, required this.config, required this.home, this.navigatorKey});

  final AppConfig config;
  final Widget home;
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  State<CoreApp> createState() => _CoreAppState();
}

class _CoreAppState extends State<CoreApp> {
  @override
  void initState() {
    super.initState();
    Brand.use(widget.config.seedColor);
    // نبدأ الموافقة والإعلانات بعد أول إطار حتى لا يتأخر ظهور التطبيق.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AdsService.instance.start(widget.config);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: CoreLang.code,
      builder: (context, lang, _) => MaterialApp(
        title: widget.config.name,
        debugShowCheckedModeBanner: false,
        navigatorKey: widget.navigatorKey,
        locale: Locale(lang),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        // التصميم أخضر وأبيض دائمًا، حتى لو كان الهاتف على الوضع الداكن.
        theme: buildBrandTheme(),
        themeMode: ThemeMode.light,
        home: AppEntry(config: widget.config, home: widget.home),
      ),
    );
  }
}
