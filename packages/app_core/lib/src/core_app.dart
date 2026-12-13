import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'ads/ads_service.dart';
import 'app_config.dart';

/// غلاف التطبيق: عربي من اليمين لليسار، وثيم فاتح وداكن، وتشغيل الإعلانات.
class CoreApp extends StatefulWidget {
  const CoreApp({
    super.key,
    required this.config,
    required this.home,
    this.navigatorKey,
  });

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
    // نبدأ الموافقة والإعلانات بعد أول إطار حتى لا يتأخر ظهور التطبيق.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AdsService.instance.start(widget.config);
    });
  }

  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: widget.config.seedColor,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: scheme.surface,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      cardTheme: const CardThemeData(margin: EdgeInsets.zero),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: widget.config.appName,
      debugShowCheckedModeBanner: false,
      navigatorKey: widget.navigatorKey,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: widget.home,
    );
  }
}
