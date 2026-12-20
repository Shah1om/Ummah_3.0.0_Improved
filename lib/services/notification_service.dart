import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class ScheduledAdhan {
  const ScheduledAdhan(
      {required this.id,
      required this.title,
      required this.body,
      required this.at});
  final int id;
  final String title;
  final String body;
  final DateTime at;
}

/// Уведомления о времени намаза. Используем неточный режим Android,
/// поэтому не нужно разрешение SCHEDULE_EXACT_ALARM.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> init() async {
    tzdata.initializeTimeZones();
    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ));
    _ready = true;
  }

  /// Запрос разрешения. Вызывается только когда пользователь сам включает уведомления.
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final androidOk = await android?.requestNotificationsPermission() ?? true;
    final iosOk =
        await ios?.requestPermissions(alert: true, badge: false, sound: true) ??
            true;
    return androidOk && iosOk;
  }

  Future<void> cancelAll() async {
    if (_ready) await _plugin.cancelAll();
  }

  /// Полностью пересоздаёт расписание. iOS допускает до 64 отложенных уведомлений.
  Future<void> replaceSchedule(List<ScheduledAdhan> items) async {
    if (!_ready) return;
    await _plugin.cancelAll();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'prayer_times',
        'Время намаза',
        channelDescription: 'Уведомления о наступлении времени намаза',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(presentSound: true),
    );
    final now = DateTime.now();
    for (final item in items.where((i) => i.at.isAfter(now)).take(60)) {
      await _plugin.zonedSchedule(
        item.id,
        item.title,
        item.body,
        tz.TZDateTime.from(item.at.toUtc(), tz.UTC),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }
}
