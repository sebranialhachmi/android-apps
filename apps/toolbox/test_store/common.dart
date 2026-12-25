// أدوات مشتركة للقطات صندوق الأدوات: حساسات وفلاش وهمية.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// أرقام المسطرة وحروف البوصلة تُرسم بخط غير محدد (خط النظام على الهاتف)،
/// و`flutter test` يفرض خط الاختبار المربع لهذا النوع، فتظهر مربعات.
/// اجعلها true بعد إضافة fontFamily لـ _RulerPainter و_DialPainter في lib.
const painterFontsFixed = true;

/// كل ملف اختبار يعمل في عملية مستقلة، وsensors_plus يحفظ أول بث لكل حساس،
/// فأول تبويب يستمع للحساس هو الذي يتلقى القراءات.
void mockDevice({required List<double> accel, List<double>? magnet}) {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(const MethodChannel('dev.fluttercommunity.plus/sensors/method'), (_) async => null);
  m.setMockMethodCallHandler(const MethodChannel('toolbox/torch'), (call) async => true);
  void feed(String name, List<double> v) => m.setMockStreamHandler(
        EventChannel('dev.fluttercommunity.plus/sensors/$name'),
        MockStreamHandler.inline(onListen: (_, sink) {
          for (var i = 0; i < 80; i++) {
            sink.success([...v, 0.0]);
          }
        }),
      );
  feed('accelerometer', accel);
  if (magnet != null) feed('magnetometer', magnet);
}
