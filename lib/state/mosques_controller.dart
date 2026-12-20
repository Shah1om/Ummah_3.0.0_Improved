import 'package:flutter/foundation.dart';

import '../core/errors.dart';
import '../data/api_client.dart';
import '../data/models.dart';
import '../services/app_services.dart';
import '../services/location_service.dart';
import '../data/datasets.dart';

/// Мечети рядом: глобальные OSM tiles, затем Overpass, затем локальный список.
class MosquesController extends ChangeNotifier {
  MosquesController(this._services);

  final AppServices _services;
  List<Mosque> mosques = [];
  bool loading = false;
  bool fromOpenStreetMap = false;
  bool fromMosqueTiles = false;
  String? notice;
  double? _lat;
  double? _lon;
  String locationLabel = '';
  bool _loadInProgress = false;
  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    if (_loadInProgress) return;
    _loadInProgress = true;
    loading = true;
    notice = null;
    _notify();
    try {
      final loc =
          await LocationService.resolve(_services.settings, preferGps: true);
      _lat = loc.point.lat;
      _lon = loc.point.lon;
      locationLabel = loc.label;

      try {
        final tiled = await _services.mosqueTiles.mosquesAround(_lat!, _lon!);
        if (tiled.isEmpty) {
          throw const ApiException(
              'В статической базе пока нет мечетей в этой области.');
        }
        mosques = tiled;
        fromOpenStreetMap = true;
        fromMosqueTiles = true;
      } catch (tilesError) {
        try {
          final live = await _services.overpass.mosquesAround(_lat!, _lon!);
          if (live.isEmpty) {
            throw const ApiException(
                'Overpass не вернул мечети для этой области.');
          }
          mosques = live;
          fromOpenStreetMap = true;
          fromMosqueTiles = false;
          notice =
              'Основная база мечетей временно недоступна. Список получен через резервный OpenStreetMap API.';
        } catch (overpassError) {
          fromOpenStreetMap = false;
          fromMosqueTiles = false;
          mosques = curatedMosquesSterlitamak
              .where((m) => m.distanceFrom(_lat!, _lon!) < 50000)
              .toList();
          notice = mosques.isEmpty
              ? 'Не удалось загрузить базу мечетей (${userMessage(tilesError)}; ${userMessage(overpassError)}). Локальный список есть только для Стерлитамака.'
              : 'Онлайн-источники временно недоступны. Показан проверенный локальный список.';
        }
      }
      _sort();
    } catch (e) {
      notice = userMessage(e);
    } finally {
      _loadInProgress = false;
      loading = false;
      _notify();
    }
  }

  void _sort() {
    if (_lat == null || _lon == null) return;
    mosques.sort((a, b) =>
        a.distanceFrom(_lat!, _lon!).compareTo(b.distanceFrom(_lat!, _lon!)));
  }

  double? distanceTo(Mosque m) =>
      (_lat == null || _lon == null) ? null : m.distanceFrom(_lat!, _lon!);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
