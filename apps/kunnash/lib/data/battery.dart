import 'package:flutter/services.dart';

/// إعدادات البطارية في أندرويد: بعض الهواتف تؤخر تذكيرات التطبيق المغلق حتى يُفتح.
class Battery {
  static const _ch = MethodChannel('kunnash/battery');

  /// هل التطبيق «غير مقيّد» في توفير البطارية؟
  static Future<bool> unrestricted() async {
    try {
      return await _ch.invokeMethod<bool>('isIgnoringBatteryOptimizations') ?? true;
    } catch (_) {
      return true;
    }
  }

  static Future<void> openBatterySettings() async {
    try {
      await _ch.invokeMethod('openBatterySettings');
    } catch (_) {}
  }

  static Future<void> openAppSettings() async {
    try {
      await _ch.invokeMethod('openAppSettings');
    } catch (_) {}
  }

  static Future<String> manufacturer() async {
    try {
      return (await _ch.invokeMethod<String>('manufacturer') ?? '').toLowerCase();
    } catch (_) {
      return '';
    }
  }
}
