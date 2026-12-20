import '../core/geo.dart';

// ---------- Намаз ----------

enum Prayer {
  fajr('Фаджр', 'Fajr'),
  sunrise('Восход', 'Sunrise'),
  dhuhr('Зухр', 'Dhuhr'),
  asr('Аср', 'Asr'),
  maghrib('Магриб', 'Maghrib'),
  isha('Иша', 'Isha');

  const Prayer(this.titleRu, this.apiKey);
  final String titleRu;

  /// Ключ в ответе aladhan.
  final String apiKey;

  /// Восход — не намаз, уведомлений для него нет.
  bool get isObligatory => this != Prayer.sunrise;
}

/// Методы расчёта. id — число, которое принимает API aladhan.
enum CalcMethod {
  shia(0, 'Шиитский (Джафари)'),
  karachi(1, 'Университет Карачи'),
  isna(2, 'ISNA (Северная Америка)'),
  mwl(3, 'Лига мусульманского мира'),
  ummAlQura(4, 'Умм аль-Кура (Мекка)'),
  egypt(5, 'Египетский комитет'),
  tehran(7, 'Университет Тегерана'),
  france(12, 'UOIF (Франция)'),
  turkey(13, 'Диянет (Турция)'),
  russia(14, 'Духовное управление мусульман России');

  const CalcMethod(this.id, this.label);
  final int id;
  final String label;

  static CalcMethod fromId(int id) => CalcMethod.values
      .firstWhere((m) => m.id == id, orElse: () => CalcMethod.russia);
}

/// Параметры расчёта времени намаза.
class PrayerCalcSettings {
  const PrayerCalcSettings(
      {required this.method, required this.school, required this.tune});

  final CalcMethod method;

  /// 0 — шафиитский/ханбалитский/маликитский, 1 — ханафитский (влияет на аср).
  final int school;

  /// Поправки в минутах для фаджр, зухр, аср, магриб, иша.
  final Map<Prayer, int> tune;

  /// Строка tune для aladhan. Порядок: Imsak, Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha, Midnight.
  String get tuneParam {
    int t(Prayer p) => tune[p] ?? 0;
    return [
      0,
      t(Prayer.fajr),
      0,
      t(Prayer.dhuhr),
      t(Prayer.asr),
      t(Prayer.maghrib),
      t(Prayer.isha),
      0
    ].join(',');
  }

  String get cacheKey => '${method.id}|$school|$tuneParam';
}

/// Точка, для которой считаем время. utcOffsetHours — часовой пояс этой точки.
class GeoPoint {
  const GeoPoint(this.lat, this.lon, this.utcOffsetHours);
  final double lat;
  final double lon;
  final double utcOffsetHours;
}

class HijriDate {
  const HijriDate({required this.day, required this.month, required this.year});
  final int day;
  final int month;
  final int year;

  static const _monthsRu = [
    'Мухаррам',
    'Сафар',
    'Раби аль-авваль',
    'Раби ас-сани',
    'Джумада аль-уля',
    'Джумада ас-сани',
    'Раджаб',
    'Шаабан',
    'Рамадан',
    'Шавваль',
    'Зуль-када',
    'Зуль-хиджа',
  ];

  String get monthRu {
    final i = month - 1;
    return _monthsRu[i < 0 ? 0 : (i > 11 ? 11 : i)];
  }

  String get formatted => '$day $monthRu $year г.х.';

  Map<String, dynamic> toJson() => {'d': day, 'm': month, 'y': year};
  factory HijriDate.fromJson(Map<String, dynamic> j) =>
      HijriDate(day: j['d'] as int, month: j['m'] as int, year: j['y'] as int);
}

/// Времена намаза на один календарный день.
class PrayerDay {
  PrayerDay(
      {required this.date,
      required this.times,
      required this.hijri,
      required this.utcOffsetHours});

  /// Локальная календарная дата места расчёта.
  final DateTime date;

  /// Времена в формате HH:mm, ключ — Prayer.
  final Map<Prayer, String> times;
  final HijriDate hijri;
  final double utcOffsetHours;

  /// Момент намаза как UTC-время (сравнивать с DateTime.now().toUtc()).
  DateTime instantOf(Prayer p) {
    final parts = times[p]!.split(':');
    final h = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    return DateTime.utc(date.year, date.month, date.day, h, m)
        .subtract(Duration(minutes: (utcOffsetHours * 60).round()));
  }

  factory PrayerDay.fromAladhan({
    required DateTime date,
    required Map<String, dynamic> data,
    required double utcOffsetHours,
  }) {
    final timings = data['timings'] as Map<String, dynamic>;
    final hijriJson =
        (data['date'] as Map<String, dynamic>)['hijri'] as Map<String, dynamic>;
    final times = <Prayer, String>{
      for (final p in Prayer.values)
        p: _cleanTime(timings[p.apiKey].toString()),
    };
    return PrayerDay(
      date: DateTime(date.year, date.month, date.day),
      times: times,
      hijri: HijriDate(
        day: int.parse(hijriJson['day'].toString()),
        month: int.parse(((hijriJson['month'] as Map)['number']).toString()),
        year: int.parse(hijriJson['year'].toString()),
      ),
      utcOffsetHours: utcOffsetHours,
    );
  }

  /// "05:12 (+05)" -> "05:12"
  static String _cleanTime(String raw) =>
      raw.trim().split(' ').first.substring(0, 5);

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'times': times.map((k, v) => MapEntry(k.name, v)),
        'hijri': hijri.toJson(),
        'offset': utcOffsetHours,
      };

  factory PrayerDay.fromJson(Map<String, dynamic> j) => PrayerDay(
        date: DateTime.parse(j['date'] as String),
        times: {
          for (final p in Prayer.values)
            p: (j['times'] as Map)[p.name] as String,
        },
        hijri: HijriDate.fromJson(Map<String, dynamic>.from(j['hijri'] as Map)),
        utcOffsetHours: (j['offset'] as num).toDouble(),
      );
}

/// Следующий обязательный намаз после момента nowUtc.
typedef NextPrayer = ({Prayer prayer, DateTime at});

NextPrayer? nextPrayerAfter(
    DateTime nowUtc, PrayerDay today, PrayerDay? tomorrow) {
  for (final p in Prayer.values) {
    if (!p.isObligatory) continue;
    final at = today.instantOf(p);
    if (at.isAfter(nowUtc)) return (prayer: p, at: at);
  }
  if (tomorrow != null) {
    return (prayer: Prayer.fajr, at: tomorrow.instantOf(Prayer.fajr));
  }
  return null;
}

// ---------- Города и мечети ----------

class Mosque {
  const Mosque({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    this.address,
    this.hazrat,
    this.note,
    this.isCurated = false,
  });

  final String id;
  final String name;
  final double lat;
  final double lon;
  final String? address;
  final String? hazrat;
  final String? note;

  /// true — запись из проверенного локального списка, false — из OpenStreetMap.
  final bool isCurated;

  double distanceFrom(double lat0, double lon0) =>
      haversineMeters(lat0, lon0, lat, lon);
}

// ---------- Коран ----------

class SurahInfo {
  const SurahInfo({
    required this.number,
    required this.nameAr,
    required this.nameEn,
    required this.meaning,
    required this.ayahCount,
  });
  final int number;
  final String nameAr;
  final String nameEn;
  final String meaning;
  final int ayahCount;

  factory SurahInfo.fromJson(Map<String, dynamic> j) => SurahInfo(
        number: j['number'] as int,
        nameAr: j['name'] as String,
        nameEn: j['englishName'] as String,
        meaning: (j['englishNameTranslation'] ?? '') as String,
        ayahCount: j['numberOfAyahs'] as int,
      );
}

class Ayah {
  const Ayah({
    required this.globalNumber,
    required this.numberInSurah,
    required this.arabic,
    required this.translation,
    required this.transliteration,
  });
  final int globalNumber;
  final int numberInSurah;
  final String arabic;
  final String translation;
  final String transliteration;

  Map<String, dynamic> toJson() => {
        'g': globalNumber,
        'n': numberInSurah,
        'a': arabic,
        't': translation,
        'tr': transliteration,
      };

  factory Ayah.fromJson(Map<String, dynamic> j) => Ayah(
        globalNumber: j['g'] as int,
        numberInSurah: j['n'] as int,
        arabic: j['a'] as String,
        translation: j['t'] as String,
        transliteration: j['tr'] as String,
      );
}

// ---------- Знания ----------

class Hadith {
  const Hadith(
      {required this.text, required this.narrator, required this.source});
  final String text;
  final String narrator;
  final String source;
}

class HistoricalEvent {
  const HistoricalEvent(
      {required this.hijriMonth,
      required this.hijriDay,
      required this.title,
      required this.text});
  final int hijriMonth;
  final int hijriDay;
  final String title;
  final String text;
}

class SunnahTip {
  const SunnahTip(
      {required this.title, required this.text, required this.source});
  final String title;
  final String text;
  final String source;
}

// ---------- Видео ----------

class VideoLesson {
  const VideoLesson(
      {required this.title,
      required this.url,
      required this.category,
      this.author});
  final String title;
  final String url;
  final String category;
  final String? author;
}
