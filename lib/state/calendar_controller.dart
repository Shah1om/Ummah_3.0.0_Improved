import 'package:flutter/foundation.dart';

import '../core/errors.dart';
import '../data/datasets.dart';
import '../data/models.dart';
import '../services/app_services.dart';
import '../services/location_service.dart';

/// Исламский календарь: день, времена намаза, хадис, сунна и событие по хиджре.
class CalendarController extends ChangeNotifier {
  CalendarController(this._services) {
    final now = DateTime.now();
    selected = DateTime(now.year, now.month, now.day);
  }

  final AppServices _services;

  late DateTime selected;
  PrayerDay? day;
  bool loading = false;
  String? error;
  Hadith? hadith;
  SunnahTip? sunnah;
  HistoricalEvent? event;

  Future<void> load({DateTime? date}) async {
    if (date != null) selected = DateTime(date.year, date.month, date.day);
    loading = true;
    error = null;
    notifyListeners();
    try {
      final loc = await LocationService.resolve(_services.settings);
      day = await _services.prayers
          .day(selected, loc.point, _services.settings.calcSettings);
      await _pickContent(day!);
    } catch (e) {
      error = userMessage(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void shift(int days) => load(date: selected.add(Duration(days: days)));

  Future<void> _pickContent(PrayerDay d) async {
    final dayOfYear = selected.difference(DateTime(selected.year, 1, 1)).inDays;
    // Сначала хадис из большого сборника, при ошибке сети — из встроенного списка.
    hadith = await _services.hadiths.forDay(selected) ??
        hadiths[dayOfYear % hadiths.length];
    sunnah =
        sunnahTips[(d.hijri.day - 1 + sunnahTips.length) % sunnahTips.length];
    // Событие показываем только если оно привязано к этой дате хиджры — без случайных подстановок.
    final matches = historicalEvents
        .where(
            (e) => e.hijriMonth == d.hijri.month && e.hijriDay == d.hijri.day)
        .toList();
    event = matches.isEmpty ? null : matches.first;
  }
}
