/// Константы приложения: адреса API, города по умолчанию, версии ключей.
abstract final class ApiHosts {
  static const aladhan = 'api.aladhan.com';
  static const quran = 'api.alquran.cloud';
  static const jsdelivr = 'cdn.jsdelivr.net';
  static const githubRaw = 'raw.githubusercontent.com';
  static const audioCdn = 'cdn.islamic.network';
  static const overpass = 'overpass-api.de';
  static const noaa = 'www.ngdc.noaa.gov';
}

/// Публичный ключ из документации NOAA. Для большой нагрузки получите свой.
const noaaDeclinationKey = 'zNEw7';

/// Кааба.
const kaabaLat = 21.4225;
const kaabaLon = 39.8262;

/// Города, которые можно выбрать вместо GPS. utcOffset — фиксированный сдвиг (Россия без перехода на летнее время).
class CityPreset {
  const CityPreset(
      {required this.id,
      required this.name,
      required this.lat,
      required this.lon,
      required this.utcOffset});
  final String id;
  final String name;
  final double lat;
  final double lon;
  final double utcOffset;
}

const defaultCityId = 'sterlitamak';

const cityPresets = <CityPreset>[
  CityPreset(
      id: 'sterlitamak',
      name: 'Стерлитамак',
      lat: 53.6333,
      lon: 55.9500,
      utcOffset: 5),
  CityPreset(id: 'ufa', name: 'Уфа', lat: 54.7388, lon: 55.9721, utcOffset: 5),
  CityPreset(
      id: 'kazan', name: 'Казань', lat: 55.7961, lon: 49.1064, utcOffset: 3),
  CityPreset(
      id: 'moscow', name: 'Москва', lat: 55.7558, lon: 37.6173, utcOffset: 3),
  CityPreset(
      id: 'spb',
      name: 'Санкт-Петербург',
      lat: 59.9343,
      lon: 30.3351,
      utcOffset: 3),
];

/// Радиус поиска мечетей, метров.
const mosqueSearchRadiusM = 20000;

const gregorianMonthsRu = [
  'Январь',
  'Февраль',
  'Март',
  'Апрель',
  'Май',
  'Июнь',
  'Июль',
  'Август',
  'Сентябрь',
  'Октябрь',
  'Ноябрь',
  'Декабрь',
];

// ---- Коран и хадисы: fawazahmed0/quran-api и fawazahmed0/hadith-api (бесплатно, без ключа) ----

/// Русские переводы Корана: издание -> подпись в настройках.
const quranTranslations = <String, String>{
  'rus-elmirkuliev': 'Кулиев',
  'rus-abuadel': 'Абу Адель',
  'rus-magomednuriosma': 'Османов',
  'rus-vporokhova': 'Порохова',
  'rus-ignatyyulianovi': 'Крачковский',
};
const defaultQuranTranslation = 'rus-elmirkuliev';
const quranArabicEdition = 'ara-quranuthmanienc';
const quranTransliterationEdition = 'ara-quran-la';

/// Каталог чтецов. Аудио передаётся потоком с CDN, файлы не включены в APK.
class QuranReciter {
  const QuranReciter(
      {required this.id, required this.name, required this.source});

  /// Идентификатор аудио-издания CDN Islamic Network.
  final String id;
  final String name;
  final String source;
}

const quranReciters = <QuranReciter>[
  QuranReciter(
      id: 'ar.alafasy',
      name: 'Мишари Рашид аль-Афаси',
      source: 'Islamic Network CDN'),
  QuranReciter(
      id: 'ar.sudais',
      name: 'Абдуррахман ас-Судайс',
      source: 'Islamic Network CDN'),
  QuranReciter(
      id: 'ar.husary',
      name: 'Махмуд Халиль аль-Хусари',
      source: 'Islamic Network CDN'),
  QuranReciter(
      id: 'ar.minshawi',
      name: 'Мухаммад Сиддик аль-Миншави',
      source: 'Islamic Network CDN'),
  QuranReciter(
      id: 'ar.shaatree',
      name: 'Абу Бакр аш-Шатри',
      source: 'Islamic Network CDN'),
  QuranReciter(
      id: 'ar.mahermuaiqly',
      name: 'Махер аль-Муайкли',
      source: 'Islamic Network CDN'),
  QuranReciter(
      id: 'ar.ajamy', name: 'Ахмад аль-Аджами', source: 'Islamic Network CDN'),
  QuranReciter(
      id: 'ar.muhammadayoub',
      name: 'Мухаммад Айюб',
      source: 'Islamic Network CDN'),
];

/// Хадисы: сборник с русским переводом.
const hadithEdition = 'rus-bukhari';
const hadithCollectionName = 'Сахих аль-Бухари';
const hadithCollectionSize = 7563;
