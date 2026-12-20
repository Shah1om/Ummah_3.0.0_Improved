import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audio_service/audio_service.dart';

import 'services/quran_audio_handler.dart';
import 'app.dart';
import 'data/app_settings.dart';
import 'services/app_services.dart';
import 'services/notification_service.dart';
import 'state/calendar_controller.dart';
import 'state/mosques_controller.dart';
import 'state/prayer_controller.dart';
import 'state/qibla_controller.dart';
import 'state/quran_controller.dart';
import 'state/tasbih_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final quranAudio = await AudioService.init(
    builder: () => QuranAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'ru.ummah.app.audio',
      androidNotificationChannelName: 'Воспроизведение Корана',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    ),
  );

  final prefs = await SharedPreferences.getInstance();
  final notifications = NotificationService();

  try {
    await notifications.init();
  } catch (e) {
    debugPrint('Уведомления недоступны: $e');
  }

  final services = AppServices(
    settings: AppSettings(prefs),
    notifications: notifications,
    quranAudio: quranAudio,
    httpClient: http.Client(),
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<AppServices>(
          create: (_) => services,
          dispose: (_, value) => value.dispose(),
        ),
        ChangeNotifierProvider<AppSettings>.value(
          value: services.settings,
        ),
        ChangeNotifierProvider(
          create: (c) => PrayerController(c.read<AppServices>()),
        ),
        ChangeNotifierProvider(
          create: (c) => CalendarController(c.read<AppServices>()),
        ),
        ChangeNotifierProvider(
          create: (c) => QiblaController(c.read<AppServices>()),
        ),
        ChangeNotifierProvider(
          create: (c) => MosquesController(c.read<AppServices>()),
        ),
        ChangeNotifierProvider(
          create: (c) => QuranController(c.read<AppServices>()),
        ),
        ChangeNotifierProvider(
          create: (c) => TasbihController(c.read<AppServices>()),
        ),
      ],
      child: const UmmahApp(),
    ),
  );
}
