import 'package:http/http.dart' as http;

import '../core/config.dart';
import 'api_client.dart';
import 'disk_cache.dart';
import 'models.dart';

/// Коран.
/// Список сур — alquran.cloud. Тексты, перевод и транслитерация — fawazahmed0/quran-api
/// (по одной суре за запрос, с запасным адресом на GitHub). Всё кэшируется на устройстве.
class QuranApi {
  QuranApi(this._client, {DiskCache? cache}) : _cache = cache ?? DiskCache();

  final http.Client _client;
  final DiskCache _cache;

  static const _chapterTimeout = Duration(seconds: 8);

  /// Список сур (названия, количество аятов). Данные не меняются — кэш на устройстве.
  Future<List<SurahInfo>> surahs() async {
    final cached = await _cache.read('surahs');
    if (cached is List) {
      return cached.map((e) => SurahInfo.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    }
    final json = await getJson(_client, Uri.https(ApiHosts.quran, '/v1/surah'));
    final list = (json as Map<String, dynamic>)['data'] as List;
    await _cache.write('surahs', list);
    return list.map((e) => SurahInfo.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Аяты суры.
  /// [globalOffset] — число аятов в предыдущих сурах; нужно для аудио (номер аята во всём Коране).
  Future<List<Ayah>> surah(
    int number, {
    required String translation,
    required int globalOffset,
  }) async {
    final key = 'quran_${number}_$translation';
    final cached = await _cache.read(key);
    if (cached is List) {
      return cached.map((e) => Ayah.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    }

    final results = await Future.wait([
      _chapter(quranArabicEdition, number),
      _chapter(translation, number),
      _chapter(quranTransliterationEdition, number),
    ]);
    final arabic = results[0];
    final translated = results[1];
    final translit = results[2];

    final verses = arabic.keys.toList()..sort();
    final ayahs = [
      for (final v in verses)
        Ayah(
          globalNumber: globalOffset + v,
          numberInSurah: v,
          arabic: arabic[v] ?? '',
          translation: translated[v] ?? '',
          transliteration: translit[v] ?? '',
        ),
    ];

    await _cache.write(key, ayahs.map((a) => a.toJson()).toList());
    return ayahs;
  }

  /// Один файл суры в одном издании: номер аята -> текст.
  Future<Map<int, String>> _chapter(String edition, int number) async {
    final attempts = [
      (ApiHosts.jsdelivr, '/gh/fawazahmed0/quran-api@1/editions/$edition/$number.json'),
      (ApiHosts.githubRaw, '/fawazahmed0/quran-api/1/editions/$edition/$number.json'),
    ];
    Object? lastError;
    for (final (host, path) in attempts) {
      try {
        final json = await getJson(_client, Uri.https(host, path), timeout: _chapterTimeout)
            as Map<String, dynamic>;
        // У разных изданий верхний ключ называется по-разному: "quran" или "chapter".
        final list = (json['quran'] ?? json['chapter']) as List;
        return {
          for (final item in list.cast<Map>()) (item['verse'] as int): item['text'] as String,
        };
      } catch (e) {
        lastError = e;
      }
    }
    throw lastError ?? const ApiException('Не удалось загрузить суру.');
  }

  // Ссылки на аудио кешируются в памяти, чтобы при переходе к следующему аяту
  // не запрашивать один и тот же адрес повторно.
  final Map<String, String> _audioUrlCache = {};

  /// Получает точную ссылку аудио из Al Quran Cloud для выбранного издания.
  /// API возвращает фактический CDN-адрес и подходящий битрейт конкретного чтеца.
  Future<String> audioUrl(int globalAyahNumber, {String reciterId = 'ar.alafasy'}) async {
    if (globalAyahNumber < 1 || globalAyahNumber > 6236) {
      throw RangeError.range(globalAyahNumber, 1, 6236, 'globalAyahNumber');
    }
    if (!quranReciters.any((reader) => reader.id == reciterId)) {
      throw ArgumentError.value(reciterId, 'reciterId', 'Неизвестный чтец Корана');
    }

    final key = '$reciterId/$globalAyahNumber';
    final cached = _audioUrlCache[key];
    if (cached != null) return cached;

    final json = await getJson(
      _client,
      Uri.https(ApiHosts.quran, '/v1/ayah/$globalAyahNumber/$reciterId'),
    ) as Map<String, dynamic>;
    final data = json['data'] as Map<String, dynamic>?;
    final rawUrl = data?['audio'] as String?;
    final uri = rawUrl == null ? null : Uri.tryParse(rawUrl);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const ApiException('Сервер не предоставил аудио для выбранного чтеца.');
    }

    _audioUrlCache[key] = uri.toString();
    return uri.toString();
  }
}
