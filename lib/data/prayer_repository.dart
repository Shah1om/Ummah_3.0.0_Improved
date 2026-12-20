import '../core/geo.dart';
import 'aladhan_api.dart';
import 'app_settings.dart';
import 'models.dart';

/// Времена намаза с двухуровневым кэшем:
/// память -> сохранённый день -> сеть.
///
/// При отсутствии сети возвращает последний сохранённый
/// результат для того же места и метода расчёта.
class PrayerRepository {
  PrayerRepository(this._api, this._settings);

  final AladhanApi _api;
  final AppSettings _settings;

  // Map literal сохраняет порядок вставки элементов.
  // Это позволяет реализовать простую LRU-стратегию.
  final Map<String, PrayerDay> _memory = <String, PrayerDay>{};

  // Запросы, которые уже выполняются.
  // Одинаковые запросы используют один Future.
  final Map<String, Future<PrayerDay>> _inFlight =
      <String, Future<PrayerDay>>{};

  static const _maxMemoryEntries = 64;

  Future<PrayerDay> day(
    DateTime date,
    GeoPoint point,
    PrayerCalcSettings s,
  ) async {
    final key = '${date.year}-${pad2(date.month)}-${pad2(date.day)}'
        '|${point.lat.toStringAsFixed(3)}'
        '|${point.lon.toStringAsFixed(3)}'
        '|${s.cacheKey}';

    // Проверяем оперативный кэш.
    final inMemory = _memory.remove(key);

    if (inMemory != null) {
      // Перемещаем запись в конец: обновляем позицию LRU.
      _memory[key] = inMemory;
      return inMemory;
    }

    // Если такой запрос уже выполняется, используем его.
    final pending = _inFlight[key];

    if (pending != null) {
      return pending;
    }

    // Создаём новый запрос.
    final request = _loadDay(key, date, point, s);
    _inFlight[key] = request;

    try {
      return await request;
    } finally {
      _inFlight.remove(key);
    }
  }

  Future<PrayerDay> _loadDay(
    String key,
    DateTime date,
    GeoPoint point,
    PrayerCalcSettings s,
  ) async {
    try {
      // Сначала пробуем получить свежие данные из API.
      final fresh = await _api.timings(date, point, s);

      // Сохраняем результат в оперативном кэше.
      _memory[key] = fresh;

      // Ограничиваем размер кэша.
      while (_memory.length > _maxMemoryEntries) {
        _memory.remove(_memory.keys.first);
      }

      // Сохраняем результат на устройстве.
      await _settings.saveDay(key, fresh);

      return fresh;
    } catch (_) {
      // При ошибке сети используем ранее сохранённые данные.
      final saved = _settings.cachedDay(key);

      if (saved != null) {
        _memory[key] = saved;
        return saved;
      }

      // Если сохранённых данных нет, передаём ошибку дальше.
      rethrow;
    }
  }
}
