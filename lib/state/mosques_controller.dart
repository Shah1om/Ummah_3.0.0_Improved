import 'package:flutter/foundation.dart';

import '../core/errors.dart';
import '../data/api_client.dart';
import '../data/models.dart';
import '../services/app_services.dart';
import '../services/location_service.dart';
import '../data/datasets.dart';

/// Мечети рядом: OpenStreetMap, при недоступности — проверенный локальный список (если он рядом).
class MosquesController extends ChangeNotifier {
  MosquesController(this._services);

  final AppServices _services;
  List<Mosque> mosques = [];
  bool loading = false;
  bool fromOpenStreetMap = false;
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
      final loc = await LocationService.resolve(_services.settings, preferGps: true);
      _lat = loc.point.lat;
      _lon = loc.point.lon;
      locationLabel = loc.label;

      try {
        final found = await _services.overpass.mosquesAround(_lat!, _lon!);
        if (found.isEmpty) throw const ApiException('Поблизости не найдено мечетей в базе карт.');
        mosques = found;
        fromOpenStreetMap = true;
      } on ApiException catch (e) {
        fromOpenStreetMap = false;
        mosques = curatedMosquesSterlitamak
            .where((m) => m.distanceFrom(_lat!, _lon!) < 50000)
            .toList();
        notice = mosques.isEmpty
            ? '${e.message} Локальный список есть только для Стерлитамака.'
            : '${e.message} Показан проверенный локальный список.';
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
    mosques.sort((a, b) => a.distanceFrom(_lat!, _lon!).compareTo(b.distanceFrom(_lat!, _lon!)));
  }

  double? distanceTo(Mosque m) => (_lat == null || _lon == null) ? null : m.distanceFrom(_lat!, _lon!);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
