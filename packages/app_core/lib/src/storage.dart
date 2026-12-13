import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// تخزين بسيط على الجهاز فقط (لا خادم ولا حسابات).
///
/// كل تطبيق يحفظ بياناته كقائمة JSON تحت مفتاح واحد.
class LocalStore {
  LocalStore._(this._prefs);

  final SharedPreferences _prefs;
  static LocalStore? _instance;

  static Future<LocalStore> open() async {
    return _instance ??= LocalStore._(await SharedPreferences.getInstance());
  }

  /// للاختبارات فقط.
  static void resetForTests() => _instance = null;

  List<Map<String, dynamic>> readList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeList(String key, List<Map<String, dynamic>> items) =>
      _prefs.setString(key, jsonEncode(items));

  Map<String, dynamic>? readMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeMap(String key, Map<String, dynamic>? value) => value == null
      ? _prefs.remove(key)
      : _prefs.setString(key, jsonEncode(value));

  String? getString(String key) => _prefs.getString(key);
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);
  bool getBool(String key, {bool fallback = false}) =>
      _prefs.getBool(key) ?? fallback;
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);
  int getInt(String key, {int fallback = 0}) => _prefs.getInt(key) ?? fallback;
  Future<void> setInt(String key, int value) => _prefs.setInt(key, value);
}

/// معرّف فريد بسيط دون مكتبات إضافية.
String newId() =>
    '${DateTime.now().microsecondsSinceEpoch}${DateTime.now().hashCode & 0xfff}';
