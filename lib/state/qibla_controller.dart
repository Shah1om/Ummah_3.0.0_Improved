import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../core/geo.dart';
import '../data/models.dart';
import '../services/app_services.dart';
import '../services/location_service.dart';

/// Кибла: азимут на Каабу, истинный курс устройства (с учётом склонения) и сглаживание.
class QiblaController extends ChangeNotifier {
  QiblaController(this._services);

  final AppServices _services;
  final _smoother = CircularSmoother(0.15);
  StreamSubscription<CompassEvent>? _subscription;

  double? qibla;
  double? heading;
  double? declination;
  bool loading = true;
  bool compassAvailable = true;
  bool lowAccuracy = false;
  bool usesGps = false;
  String status = 'Определяем местоположение…';

  Future<void> start() async {
    loading = true;
    notifyListeners();
    try {
      final loc =
          await LocationService.resolve(_services.settings, preferGps: true);
      usesGps = loc.isGps;
      status = loc.isGps
          ? 'Определено по GPS'
          : 'Город: ${loc.label}. Для точности включите GPS.';
      qibla = qiblaBearing(loc.point.lat, loc.point.lon);
      declination = await _declinationFor(loc.point);
      _listen();
    } catch (_) {
      status = 'Не удалось определить местоположение';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<double?> _declinationFor(GeoPoint point) async {
    final key =
        '${point.lat.toStringAsFixed(1)}_${point.lon.toStringAsFixed(1)}';
    final cached = _services.settings.cachedDeclination(key);
    if (cached != null) return cached;
    final fresh = await _services.geomagnetic.declination(point.lat, point.lon);
    if (fresh != null) await _services.settings.saveDeclination(key, fresh);
    return fresh;
  }

  void _listen() {
    final events = FlutterCompass.events;
    if (events == null) {
      compassAvailable = false;
      return;
    }
    _subscription?.cancel();
    _subscription = events.listen(
      (event) {
        final raw = event.heading;
        if (raw == null) return;
        final smoothed = _smoother.add(raw + (declination ?? 0));
        final acc = event.accuracy;
        lowAccuracy = acc != null && acc < 1;
        // Перерисовываем только при заметном повороте (≥1°): экономит батарею и кадры.
        if (heading == null || angleDelta(smoothed, heading!).abs() >= 1) {
          heading = smoothed;
          notifyListeners();
        }
      },
      onError: (_) {
        compassAvailable = false;
        notifyListeners();
      },
    );
  }

  /// Насколько повернуть телефон (отрицательное — влево).
  double? get rotationToQibla {
    final q = qibla;
    final h = heading;
    if (q == null || h == null) return null;
    return angleDelta(q, h);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
