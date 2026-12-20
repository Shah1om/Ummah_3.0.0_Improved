import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors.dart';
import '../data/models.dart';
import '../services/app_services.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';

/// Экран времени намаза: защита от параллельной загрузки и повторного планирования.
class PrayerController extends ChangeNotifier {
  PrayerController(this._services);

  final AppServices _services;

  PrayerDay? today;
  PrayerDay? tomorrow;
  String locationLabel = '';
  GeoPoint? _point;
  bool loading = false;
  String? error;

  List<PrayerDay> monthDays = [];
  bool loadingMonth = false;
  DateTime shownMonth = DateTime(DateTime.now().year, DateTime.now().month);

  static const _notifyDays = 7;
  bool _loadInProgress = false;
  bool _monthLoadInProgress = false;
  bool _scheduleInProgress = false;
  bool _disposed = false;
  String? _lastScheduleKey;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    if (_loadInProgress) return;
    _loadInProgress = true;
    loading = true;
    error = null;
    _notify();
    try {
      final loc = await LocationService.resolve(_services.settings);
      _point = loc.point;
      locationLabel = loc.label;

      final calc = _services.settings.calcSettings;
      final now = DateTime.now();
      final results = await Future.wait([
        _services.prayers
            .day(DateTime(now.year, now.month, now.day), loc.point, calc),
        _services.prayers
            .day(DateTime(now.year, now.month, now.day + 1), loc.point, calc),
      ]);
      today = results[0];
      tomorrow = results[1];
      // Планирование не блокирует отображение главного экрана.
      unawaited(scheduleNotifications().catchError((_) {}));
    } catch (e) {
      error = userMessage(e);
    } finally {
      _loadInProgress = false;
      loading = false;
      _notify();
    }
  }

  /// Пересоздаёт расписание только при изменении даты, места или метода расчёта.
  /// Данные на ближайшие два дня переиспользуются из уже загруженного расписания.
  Future<void> scheduleNotifications() async {
    final point = _point;
    final settings = _services.settings;
    if (!settings.notificationsOn || point == null) {
      await _services.notifications.cancelAll();
      _lastScheduleKey = null;
      return;
    }
    if (_scheduleInProgress) return;

    final now = DateTime.now();
    final dateKey = '${now.year}-${now.month}-${now.day}';
    final key =
        '$dateKey|${point.lat.toStringAsFixed(3)}|${point.lon.toStringAsFixed(3)}|${settings.calcSettings.cacheKey}';
    if (_lastScheduleKey == key) return;

    _scheduleInProgress = true;
    try {
      final calc = settings.calcSettings;
      final days = <PrayerDay?>[today, tomorrow];
      final remaining =
          await Future.wait(List.generate(_notifyDays - 2, (index) async {
        final date = DateTime(now.year, now.month, now.day + index + 2);
        try {
          return await _services.prayers.day(date, point, calc);
        } catch (_) {
          return null;
        }
      }));
      days.addAll(remaining);

      final items = <ScheduledAdhan>[];
      for (var i = 0; i < days.length; i++) {
        final day = days[i];
        if (day == null) continue;
        for (final p in Prayer.values.where((p) => p.isObligatory)) {
          final at = day.instantOf(p);
          if (at.isAfter(DateTime.now().toUtc())) {
            items.add(ScheduledAdhan(
              id: i * 10 + p.index,
              title: 'Время намаза: ${p.titleRu}',
              body: 'Пора совершить намаз — ${p.titleRu.toLowerCase()}.',
              at: at,
            ));
          }
        }
      }
      await _services.notifications.replaceSchedule(items);
      _lastScheduleKey = key;
    } finally {
      _scheduleInProgress = false;
    }
  }

  Future<void> loadMonth() async {
    final point = _point;
    if (point == null || _monthLoadInProgress) return;
    _monthLoadInProgress = true;
    loadingMonth = true;
    _notify();
    try {
      monthDays = await _services.aladhan.month(
        shownMonth.year,
        shownMonth.month,
        point,
        _services.settings.calcSettings,
      );
    } catch (e) {
      error = userMessage(e);
    } finally {
      _monthLoadInProgress = false;
      loadingMonth = false;
      _notify();
    }
  }

  NextPrayer? nextPrayer(DateTime nowUtc) {
    final t = today;
    if (t == null) return null;
    return nextPrayerAfter(nowUtc, t, tomorrow);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
