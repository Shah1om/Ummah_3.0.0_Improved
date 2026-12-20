import 'package:http/http.dart' as http;

import '../core/config.dart';
import 'api_client.dart';
import 'disk_cache.dart';
import 'models.dart';

/// Хадисы из fawazahmed0/hadith-api (сборник «Сахих аль-Бухари», русский перевод).
/// Один хадис — один файл. Результат кэшируется на устройстве.
class HadithApi {
  HadithApi(this._client, {DiskCache? cache}) : _cache = cache ?? DiskCache();

  final http.Client _client;
  final DiskCache _cache;

  /// Хадис дня. Номер зависит от дня года, поэтому на один день всегда один хадис.
  /// Пропускаем пустые и слишком длинные тексты. Возвращает null при ошибке сети.
  Future<Hadith?> forDay(DateTime day) async {
    final dayOfYear = day.difference(DateTime(day.year, 1, 1)).inDays;
    var number = (dayOfYear * 7) % hadithCollectionSize + 1;
    try {
      for (var attempt = 0; attempt < 6; attempt++) {
        final hadith = await _byNumber(number);
        if (hadith != null &&
            hadith.text.length >= 60 &&
            hadith.text.length <= 450) {
          return hadith;
        }
        number = number % hadithCollectionSize + 1;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<Hadith?> _byNumber(int number) async {
    final key = 'hadith_${hadithEdition}_$number';
    final cached = await _cache.read(key);
    if (cached is Map) {
      return _toHadith(number, cached['text'] as String);
    }

    final attempts = [
      (
        ApiHosts.jsdelivr,
        '/gh/fawazahmed0/hadith-api@1/editions/$hadithEdition/$number.json'
      ),
      (
        ApiHosts.githubRaw,
        '/fawazahmed0/hadith-api/1/editions/$hadithEdition/$number.json'
      ),
    ];
    Object? lastError;
    for (final (host, path) in attempts) {
      try {
        final json = await getJson(_client, Uri.https(host, path),
            timeout: const Duration(seconds: 8)) as Map<String, dynamic>;
        final list = json['hadiths'] as List;
        if (list.isEmpty) return null;
        final text = _clean((list.first as Map)['text'] as String? ?? '');
        await _cache.write(key, {'text': text});
        return _toHadith(number, text);
      } catch (e) {
        lastError = e;
      }
    }
    throw lastError ?? const ApiException('Не удалось загрузить хадис.');
  }

  Hadith _toHadith(int number, String text) => Hadith(
        text: text,
        narrator: '',
        source: '$hadithCollectionName, хадис № $number',
      );

  /// Убираем служебные символы: переносы строк в виде «\n» и сноски вида [1].
  static String _clean(String raw) => raw
      .replaceAll(r'\n', ' ')
      .replaceAll('\n', ' ')
      .replaceAll(RegExp(r'\[\d+\]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
