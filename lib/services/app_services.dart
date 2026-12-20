import 'package:http/http.dart' as http;

import '../data/aladhan_api.dart';
import 'quran_audio_handler.dart';
import '../data/app_settings.dart';
import '../data/geomagnetic_api.dart';
import '../data/hadith_api.dart';
import '../data/overpass_api.dart';
import '../data/mosque_tiles_api.dart';
import '../data/prayer_repository.dart';
import '../data/quran_api.dart';
import 'notification_service.dart';

/// Контейнер зависимостей. Создаётся один раз в main() и передаётся через provider.
class AppServices {
  AppServices({
    required this.quranAudio,
    required this.settings,
    required this.notifications,
    required http.Client httpClient,
  })  : _httpClient = httpClient,
        aladhan = AladhanApi(httpClient),
        quran = QuranApi(httpClient),
        overpass = OverpassApi(httpClient),
        mosqueTiles = MosqueTilesApi(httpClient),
        geomagnetic = GeomagneticApi(httpClient),
        hadiths = HadithApi(httpClient) {
    prayers = PrayerRepository(aladhan, settings);
  }

  final http.Client _httpClient;

  void dispose() => _httpClient.close();

  final AppSettings settings;
  final QuranAudioHandler quranAudio;
  final NotificationService notifications;
  final AladhanApi aladhan;
  late final PrayerRepository prayers;
  final QuranApi quran;
  final OverpassApi overpass;
  final MosqueTilesApi mosqueTiles;
  final GeomagneticApi geomagnetic;
  final HadithApi hadiths;
}
