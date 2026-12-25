// أداة لقطات شاشة المتجر: تُستورد من apps/<app>/test_store/*_test.dart فقط، ولا تدخل التطبيق.
// التشغيل: cd apps/<app> && flutter test test_store
// النتيجة: store/screenshots/<app>/raw/NN.png بحجم 1080×1920 (نسبة 9:16 التي يقبلها Google Play).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final shotKey = GlobalKey();
const shotSize = Size(1080, 1920);
const shotDpr = 2.625; // شاشة 411×731 منطقية، مثل أغلب الهواتف

Directory _repoRoot() {
  var d = Directory.current.absolute;
  while (!Directory('${d.path}/packages/app_core').existsSync()) {
    d = d.parent;
  }
  return d;
}

Future<void> _load(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File(f).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

/// يحمّل الخطوط الحقيقية (تجوّل وأيقونات Material) بدل خط الاختبار المربع.
Future<void> loadStoreFonts() async {
  final root = _repoRoot().path;
  final tajawal = ['Regular', 'Medium', 'Bold', 'ExtraBold']
      .map((w) => '$root/packages/app_core/assets/fonts/Tajawal-$w.ttf')
      .toList();
  await _load('packages/app_core/Tajawal', tajawal);
  await _load('Tajawal', tajawal);
  final fl = Platform.environment['FLUTTER_ROOT'] ?? '/opt/fl/flutter';
  final mf = '$fl/bin/cache/artifacts/material_fonts';
  await _load('MaterialIcons', ['$mf/MaterialIcons-Regular.otf']);
  if (File('/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf').existsSync()) {
    await _load('Noto Color Emoji', ['/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf']);
  }
  await _load('Roboto', ['$mf/Roboto-Regular.ttf', '$mf/Roboto-Medium.ttf', '$mf/Roboto-Bold.ttf']);
}

/// يجهّز شاشة الاختبار بحجم الهاتف ويُظهر الظلال.
void setupShotView(WidgetTester tester) {
  tester.view.physicalSize = shotSize;
  tester.view.devicePixelRatio = shotDpr;
  debugDisableShadows = false;
  addTearDown(() {
    tester.view.reset();
    debugDisableShadows = true;
  });
}

/// يلف التطبيق بالحدود التي تُلتقط منها الصورة.
Widget shotFrame(Widget app) => RepaintBoundary(key: shotKey, child: app);

/// يلتقط الشاشة الحالية ويحفظها.
Future<void> takeShot(WidgetTester tester, String app, String name) async {
  await tester.pumpAndSettle();
  final boundary = shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final ui.Image img = await boundary.toImage(pixelRatio: shotDpr);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  final dir = Directory('${_repoRoot().path}/store/screenshots/$app/raw')..createSync(recursive: true);
  File('${dir.path}/$name.png').writeAsBytesSync(bytes!);
}

/// يحمّل الصور (مثل الشعار) قبل الالتقاط حتى لا تظهر فارغة.
Future<void> precacheAll(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      final w = e.widget as Image;
      await precacheImage(w.image, e);
    }
  });
  await tester.pumpAndSettle();
}
