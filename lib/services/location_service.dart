import 'package:geolocator/geolocator.dart';

import '../core/config.dart';
import '../data/app_settings.dart';
import '../data/models.dart';

class ResolvedLocation {
  const ResolvedLocation({
    required this.point,
    required this.label,
    required this.isGps,
  });

  final GeoPoint point;
  final String label;
  final bool isGps;
}

/// Получение координат: GPS (с запросом разрешения) или выбранный город.
class LocationService {
  LocationService._();

  /// Возвращает текущую точку по GPS или null,
  /// если сервис выключен или доступ запрещён.
  static Future<GeoPoint?> currentPoint() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return null;
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 15),
      ),
    );

    // Для GPS-точки используем часовой пояс устройства.
    final offsetHours = DateTime.now().timeZoneOffset.inMinutes / 60;

    return GeoPoint(
      position.latitude,
      position.longitude,
      offsetHours,
    );
  }

  /// Выбор точки: при [preferGps] или включённой настройке — GPS,
  /// иначе выбранный город.
  static Future<ResolvedLocation> resolve(
    AppSettings settings, {
    bool preferGps = false,
  }) async {
    if (preferGps || settings.useGps) {
      try {
        final gps = await currentPoint();

        if (gps != null) {
          return ResolvedLocation(
            point: gps,
            label: 'По GPS',
            isGps: true,
          );
        }
      } catch (_) {
        // Нет разрешения или таймаут — используем выбранный город.
      }
    }

    final city = cityPresets.firstWhere(
      (c) => c.id == settings.cityId,
      orElse: () => cityPresets.first,
    );

    final label = (preferGps || settings.useGps)
        ? '${city.name} (GPS недоступен)'
        : city.name;

    return ResolvedLocation(
      point: GeoPoint(
        city.lat,
        city.lon,
        city.utcOffset,
      ),
      label: label,
      isGps: false,
    );
  }
}
