import 'dart:collection';

import '../core/geo.dart';
import 'aladhan_api.dart';
import 'app_settings.dart';
import 'models.dart';

/// Времена намаза с двухуровневым кэшем: память -> сохранённый день -> сеть.
/// При отсутствии сети возвращает последний сохранённый результат для того же места и метода.
class PrayerRepository {
  PrayerRepository(this._api, this._settings);

  final AladhanApi _api;
  final AppSettings _settings;
  final _memory = LinkedHashMap<String, PrayerDay>();
  final _inFlight = <String, Future<PrayerDay>>{};
  static const _maxMemoryEntries = 64;

  Future<PrayerDay> day(DateTime date, GeoPoint point, PrayerCalcSettings s) async {
    final key = '${date.year}-${pad2(date.month)}-${pad2(date.day)}'
        '|${point.lat.toStringAsFixed(3)}|${point.lon.toStringAsFixed(3)}|${s.cacheKey}';

    final inMemory = _memory.remove(key);
    if (inMemory != null) {
      _memory[key] = inMemory; // Обновляем позицию: простая LRU-стратегия.
      return inMemory;
    }
    final pending = _inFlight[key];
    if (pending != null) return pending;

    final request = _loadDay(key, date, point, s);
    _inFlight[key] = request;
    try {
      return await request;
    } finally {
      _inFlight.remove(key);
    }
  }

  Future<PrayerDay> _loadDay(String key, DateTime date, GeoPoint point, PrayerCalcSettings s) async {
    try {
      final fresh = await _api.timings(date, point, s);
      _memory[key] = fresh;
      while (_memory.length > _maxMemoryEntries) {
        _memory.remove(_memory.keys.first);
      }
      await _settings.saveDay(key, fresh);
      return fresh;
    } catch (_) {
      final saved = _settings.cachedDay(key);
      if (saved != null) {
        _memory[key] = saved;
        return saved;
      }
      rethrow;
    }
  }
}
