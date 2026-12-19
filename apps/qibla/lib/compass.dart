import 'dart:async';
import 'dart:math' as math;

import 'package:sensors_plus/sensors_plus.dart';

/// بوصلة من حساس المغناطيس والتسارع، مع تعويض ميلان الهاتف وتنعيم القراءة.
class Compass {
  Compass();

  final _out = StreamController<double>.broadcast();
  StreamSubscription<AccelerometerEvent>? _a;
  StreamSubscription<MagnetometerEvent>? _m;
  List<double>? _g;
  List<double>? _e;
  double? _heading;

  Stream<double> get headings => _out.stream;

  /// تبدأ القراءة. ترجع false إن لم يكن في الهاتف حساس مغناطيسي.
  void start({void Function()? onError}) {
    _a = accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval).listen((e) {
      _g = _lp(_g, [e.x, e.y, e.z], .15);
      _emit();
    }, onError: (_) => onError?.call(), cancelOnError: true);
    _m = magnetometerEventStream(samplingPeriod: SensorInterval.uiInterval).listen((e) {
      _e = _lp(_e, [e.x, e.y, e.z], .15);
      _emit();
    }, onError: (_) => onError?.call(), cancelOnError: true);
  }

  static List<double> _lp(List<double>? old, List<double> v, double k) =>
      old == null ? v : [for (var i = 0; i < 3; i++) old[i] + k * (v[i] - old[i])];

  void _emit() {
    final g = _g, e = _e;
    if (g == null || e == null) return;
    final h = headingFrom(g, e);
    if (h == null) return;
    // تنعيم دائري حتى لا يقفز المؤشر بين 359 و0.
    if (_heading == null) {
      _heading = h;
    } else {
      var diff = h - _heading!;
      if (diff > 180) diff -= 360;
      if (diff < -180) diff += 360;
      _heading = (_heading! + diff * .2 + 360) % 360;
    }
    _out.add(_heading!);
  }

  /// نفس حساب SensorManager.getRotationMatrix في أندرويد: الاتجاه من الشمال المغناطيسي.
  static double? headingFrom(List<double> g, List<double> e) {
    final hx = e[1] * g[2] - e[2] * g[1];
    final hy = e[2] * g[0] - e[0] * g[2];
    final hz = e[0] * g[1] - e[1] * g[0];
    final normH = math.sqrt(hx * hx + hy * hy + hz * hz);
    if (normH < .1) return null;
    final normA = math.sqrt(g[0] * g[0] + g[1] * g[1] + g[2] * g[2]);
    final ax = g[0] / normA, az = g[2] / normA;
    final ihx = hx / normH, ihy = hy / normH, ihz = hz / normH;
    final my = az * ihx - ax * ihz;
    final az2 = math.atan2(ihy, my) * 180 / math.pi;
    return (az2 + 360) % 360;
  }

  void dispose() {
    _a?.cancel();
    _m?.cancel();
    _out.close();
  }
}
