import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config.dart';
import 'models.dart';

/// Все пользовательские настройки и небольшой кэш. Один источник правды.
class AppSettings extends ChangeNotifier {
  AppSettings(this._prefs);

  final SharedPreferences _prefs;

  // ---- Расчёт времени намаза ----
  CalcMethod get method =>
      CalcMethod.fromId(_prefs.getInt('method') ?? CalcMethod.russia.id);
  Future<void> setMethod(CalcMethod m) =>
      _set(() => _prefs.setInt('method', m.id));

  int get school => _prefs.getInt('school') ?? 1;
  Future<void> setSchool(int s) => _set(() => _prefs.setInt('school', s));

  int tune(Prayer p) => _prefs.getInt('tune_${p.name}') ?? 0;
  Future<void> setTune(Prayer p, int minutes) =>
      _set(() => _prefs.setInt('tune_${p.name}', minutes));

  PrayerCalcSettings get calcSettings => PrayerCalcSettings(
        method: method,
        school: school,
        tune: {for (final p in Prayer.values) p: tune(p)},
      );

  // ---- Место ----
  bool get useGps => _prefs.getBool('use_gps') ?? false;
  Future<void> setUseGps(bool v) => _set(() => _prefs.setBool('use_gps', v));

  String get cityId => _prefs.getString('city_id') ?? defaultCityId;
  Future<void> setCityId(String id) =>
      _set(() => _prefs.setString('city_id', id));

  // ---- Уведомления ----
  bool get notificationsOn => _prefs.getBool('notifications_on') ?? true;
  Future<void> setNotificationsOn(bool v) =>
      _set(() => _prefs.setBool('notifications_on', v));

  // ---- Коран ----
  String get translationEdition {
    final v = _prefs.getString('translation_v2') ?? defaultQuranTranslation;
    return quranTranslations.containsKey(v) ? v : defaultQuranTranslation;
  }

  Future<void> setTranslationEdition(String v) =>
      _set(() => _prefs.setString('translation_v2', v));

  /// Выбранный чтец Корана. Неизвестные/устаревшие значения безопасно заменяются на аль-Афаси.
  String get audioReciter {
    final value = _prefs.getString('quran_audio_reciter') ?? 'ar.alafasy';
    return quranReciters.any((reader) => reader.id == value)
        ? value
        : 'ar.alafasy';
  }

  Future<void> setAudioReciter(String id) {
    if (!quranReciters.any((reader) => reader.id == id)) {
      throw ArgumentError.value(id, 'id', 'Неизвестный чтец Корана');
    }
    return _set(() => _prefs.setString('quran_audio_reciter', id));
  }

  bool get showTranslation => _prefs.getBool('show_translation') ?? true;
  Future<void> setShowTranslation(bool v) =>
      _set(() => _prefs.setBool('show_translation', v));

  bool get showTransliteration => _prefs.getBool('show_translit') ?? false;
  Future<void> setShowTransliteration(bool v) =>
      _set(() => _prefs.setBool('show_translit', v));

  double get arabicFontSize => _prefs.getDouble('arabic_font') ?? 26;
  Future<void> setArabicFontSize(double v) =>
      _set(() => _prefs.setDouble('arabic_font', v));

  double get textFontSize => _prefs.getDouble('text_font') ?? 16;
  Future<void> setTextFontSize(double v) =>
      _set(() => _prefs.setDouble('text_font', v));

  int get lastSurah => _prefs.getInt('last_surah') ?? 1;
  int get lastAyah => _prefs.getInt('last_ayah') ?? 1;
  Future<void> setLastRead(int surah, int ayah) => _set(() async {
        await _prefs.setInt('last_surah', surah);
        await _prefs.setInt('last_ayah', ayah);
      });

  Set<String> get bookmarks =>
      (_prefs.getStringList('bookmarks') ?? const []).toSet();
  bool isBookmarked(int surah, int ayah) => bookmarks.contains('$surah:$ayah');
  Future<void> toggleBookmark(int surah, int ayah) {
    final set = bookmarks;
    final key = '$surah:$ayah';
    if (set.contains(key)) {
      set.remove(key);
    } else {
      set.add(key);
    }
    return _set(() => _prefs.setStringList('bookmarks', set.toList()));
  }

  // ---- Тасбих ----
  int get tasbihZikrIndex => _prefs.getInt('tasbih_zikr') ?? 0;
  int get tasbihCount => _prefs.getInt('tasbih_count') ?? 0;
  int get tasbihTarget => _prefs.getInt('tasbih_target') ?? 33;
  Future<void> saveTasbih(
          {required int zikrIndex, required int count, required int target}) =>
      _set(() async {
        await _prefs.setInt('tasbih_zikr', zikrIndex);
        await _prefs.setInt('tasbih_count', count);
        await _prefs.setInt('tasbih_target', target);
      });

  // ---- Кэш ----
  double? cachedDeclination(String key) => _prefs.getDouble('decl_$key');
  Future<void> saveDeclination(String key, double v) =>
      _prefs.setDouble('decl_$key', v);

  PrayerDay? cachedDay(String key) {
    final raw = _prefs.getString('day_$key');
    if (raw == null) return null;
    try {
      return PrayerDay.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDay(String key, PrayerDay day) =>
      _prefs.setString('day_$key', jsonEncode(day.toJson()));

  Future<void> _set(Future<dynamic> Function() write) async {
    await write();
    notifyListeners();
  }
}
