import 'dart:math' as math;

import 'config.dart';

const _earthRadiusM = 6371000.0;

double _rad(double deg) => deg * math.pi / 180;
double _deg(double rad) => rad * 180 / math.pi;

/// Расстояние по прямой (формула гаверсинуса), метров.
double haversineMeters(double lat1, double lon1, double lat2, double lon2) {
  final dLat = _rad(lat2 - lat1);
  final dLon = _rad(lon2 - lon1);
  final sLat = math.sin(dLat / 2);
  final sLon = math.sin(dLon / 2);
  final a =
      sLat * sLat + math.cos(_rad(lat1)) * math.cos(_rad(lat2)) * sLon * sLon;
  return 2 * _earthRadiusM * math.asin(math.sqrt(a));
}

/// Азимут на Каабу от точки, градусы от севера по часовой стрелке (0..360).
double qiblaBearing(double lat, double lon) {
  final lat1 = _rad(lat);
  final lat2 = _rad(kaabaLat);
  final dLon = _rad(kaabaLon - lon);
  final y = math.sin(dLon) * math.cos(lat2);
  final x = math.cos(lat1) * math.sin(lat2) -
      math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
  return (_deg(math.atan2(y, x)) + 360) % 360;
}

/// Разница углов в диапазоне -180..180.
double angleDelta(double target, double current) {
  var d = (target - current) % 360;
  if (d > 180) d -= 360;
  if (d < -180) d += 360;
  return d;
}

/// Круговой низкочастотный фильтр углов. Корректно работает на переходе через 0/360°.
class CircularSmoother {
  CircularSmoother(this.alpha);
  final double alpha;
  double _x = 0, _y = 0;
  bool _started = false;

  /// Возвращает сглаженный угол 0..360.
  double add(double degrees) {
    final r = _rad(degrees);
    if (!_started) {
      _x = math.cos(r);
      _y = math.sin(r);
      _started = true;
    } else {
      _x = _x * (1 - alpha) + math.cos(r) * alpha;
      _y = _y * (1 - alpha) + math.sin(r) * alpha;
    }
    return (_deg(math.atan2(_y, _x)) + 360) % 360;
  }
}

String formatDistance(double meters) {
  if (meters < 1000) return '${(meters / 10).round() * 10} м';
  return '${(meters / 1000).toStringAsFixed(1)} км';
}

String pad2(int v) => v.toString().padLeft(2, '0');

String formatHms(Duration d) {
  final total = d.isNegative ? Duration.zero : d;
  return '${pad2(total.inHours)}:${pad2(total.inMinutes.remainder(60))}:${pad2(total.inSeconds.remainder(60))}';
}
