import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/config.dart';
import '../data/models.dart';
import '../state/calendar_controller.dart';
import '../widgets/common.dart';

const _weekdaysRu = [
  'Понедельник',
  'Вторник',
  'Среда',
  'Четверг',
  'Пятница',
  'Суббота',
  'Воскресенье'
];

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CalendarController>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CalendarController>();
    final scheme = Theme.of(context).colorScheme;
    final d = c.selected;
    final today = DateTime.now();
    final isToday =
        d.year == today.year && d.month == today.month && d.day == today.day;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Исламский календарь'),
        actions: [
          if (!isToday)
            TextButton(
                onPressed: () => c.load(date: DateTime.now()),
                child: const Text('Сегодня')),
        ],
      ),
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          final v = details.primaryVelocity ?? 0;
          if (v < -200) c.shift(1);
          if (v > 200) c.shift(-1);
        },
        child: RefreshIndicator(
          onRefresh: () => c.load(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (c.loading) const LinearProgressIndicator(),
              if (c.error != null)
                InfoCard(
                    child:
                        Text(c.error!, style: TextStyle(color: scheme.error))),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => c.shift(-1)),
                  Column(
                    children: [
                      Text(
                        '${d.day} ${gregorianMonthsRu[d.month - 1].toLowerCase()} ${d.year}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(_weekdaysRu[d.weekday - 1],
                          style: TextStyle(color: scheme.outline)),
                      if (c.day != null)
                        Text(c.day!.hijri.formatted,
                            style: TextStyle(
                                color: scheme.primary,
                                fontWeight: FontWeight.w600)),
                    ],
                  ),
                  IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => c.shift(1)),
                ],
              ),
              const SizedBox(height: 8),
              if (c.day != null) _TimesCard(day: c.day!),
              if (c.event != null) _EventCard(event: c.event!),
              if (c.hadith != null) _HadithCard(hadith: c.hadith!),
              if (c.sunnah != null)
                InfoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Сунна дня',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(c.sunnah!.title,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(c.sunnah!.text),
                      const SizedBox(height: 4),
                      Text(c.sunnah!.source,
                          style:
                              TextStyle(fontSize: 12, color: scheme.outline)),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'Даты хиджры — по расчёту aladhan и могут отличаться на ±1 день от местного объявления.',
                style: TextStyle(fontSize: 12, color: scheme.outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimesCard extends StatelessWidget {
  const _TimesCard({required this.day});
  final PrayerDay day;

  @override
  Widget build(BuildContext context) {
    final obligatory = Prayer.values.where((p) => p.isObligatory).toList();
    return InfoCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (final p in obligatory)
            Column(
              children: [
                Text(p.titleRu, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 4),
                Text(day.times[p] ?? '--:--',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
        ],
      ),
    );
  }
}

class _HadithCard extends StatelessWidget {
  const _HadithCard({required this.hadith});
  final Hadith hadith;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InfoCard(
      color: scheme.primaryContainer.withValues(alpha: 0.4),
      child: Column(
        children: [
          Text('Хадис дня', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Text(hadith.text,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontStyle: FontStyle.italic, fontSize: 16)),
          const SizedBox(height: 10),
          if (hadith.narrator.isNotEmpty)
            Text('— ${hadith.narrator}',
                style: TextStyle(fontSize: 12, color: scheme.outline)),
          Text(hadith.source,
              style: TextStyle(fontSize: 12, color: scheme.outline)),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});
  final HistoricalEvent event;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Событие дня: ${event.title}',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(event.text),
        ],
      ),
    );
  }
}
