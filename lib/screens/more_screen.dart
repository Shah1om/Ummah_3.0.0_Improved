import 'package:flutter/material.dart';

import 'calendar_screen.dart';
import 'settings_screen.dart';
import 'tasbih_screen.dart';
import 'videos_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items =
        <({IconData icon, String title, String subtitle, Widget page})>[
      (
        icon: Icons.fingerprint,
        title: 'Тасбих',
        subtitle: 'Счётчик зикров',
        page: const TasbihScreen()
      ),
      (
        icon: Icons.calendar_month,
        title: 'Исламский календарь',
        subtitle: 'Дата, хадис, сунна, события',
        page: const CalendarScreen()
      ),
      (
        icon: Icons.play_circle,
        title: 'Обучение',
        subtitle: 'Видеоуроки по намазу, омовению и вере',
        page: const VideosScreen()
      ),
      (
        icon: Icons.settings,
        title: 'Настройки',
        subtitle: 'Метод расчёта, место, уведомления',
        page: const SettingsScreen()
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Ещё')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final item in items)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(child: Icon(item.icon)),
                title: Text(item.title),
                subtitle: Text(item.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => item.page)),
              ),
            ),
        ],
      ),
    );
  }
}
