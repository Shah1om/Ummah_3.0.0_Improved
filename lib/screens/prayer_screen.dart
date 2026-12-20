import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/config.dart';
import '../core/theme.dart';
import '../core/geo.dart';
import '../data/models.dart';
import '../state/prayer_controller.dart';
import '../widgets/common.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  bool _monthView = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PrayerController>().load();
    });
  }

  void _toggleView(PrayerController c) {
    setState(() => _monthView = !_monthView);
    if (_monthView && c.monthDays.isEmpty) c.loadMonth();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PrayerController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Время намаза'),
        actions: [
          IconButton(
            tooltip: _monthView ? 'Сегодня' : 'Расписание на месяц',
            icon: Icon(_monthView ? Icons.today : Icons.calendar_month),
            onPressed: () => _toggleView(c),
          ),
          IconButton(
              tooltip: 'Обновить',
              icon: const Icon(Icons.refresh),
              onPressed: c.load),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: c.load,
        child: _monthView ? _MonthView(c) : _TodayView(c),
      ),
    );
  }
}

/// Прокручиваемый контейнер для состояний без списка (нужен для pull-to-refresh).
Widget _scrollableMessage(Widget child) =>
    ListView(children: [SizedBox(height: 420, child: child)]);

class _TodayView extends StatelessWidget {
  const _TodayView(this.c);
  final PrayerController c;

  @override
  Widget build(BuildContext context) {
    final today = c.today;
    if (today == null) {
      if (c.error != null) {
        return _scrollableMessage(
          ErrorView(
            message: c.error!,
            onRetry: c.load,
          ),
        );
      }

      return _scrollableMessage(
        const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (c.loading) const LinearProgressIndicator(),
        _PrayerHero(controller: c),
        if (c.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(c.error!, style: TextStyle(color: scheme.error)),
          ),
        _PrayerScheduleRows(controller: c, today: today),
      ],
    );
  }
}

class _PrayerScheduleRows extends StatelessWidget {
  const _PrayerScheduleRows({required this.controller, required this.today});
  final PrayerController controller;
  final PrayerDay today;

  @override
  Widget build(BuildContext context) {
    // Список обновляет выделение раз в минуту, а не каждую секунду.
    return StreamBuilder<DateTime>(
      stream:
          Stream.periodic(const Duration(minutes: 1), (_) => DateTime.now()),
      initialData: DateTime.now(),
      builder: (context, snapshot) {
        final next =
            controller.nextPrayer((snapshot.data ?? DateTime.now()).toUtc());
        return Column(
          children: [
            for (final prayer in Prayer.values)
              _PrayerRow(
                prayer: prayer,
                time: today.times[prayer] ?? '--:--',
                isNext: next != null && next.prayer == prayer,
              ),
          ],
        );
      },
    );
  }
}

class _PrayerHero extends StatelessWidget {
  const _PrayerHero({required this.controller});
  final PrayerController controller;

  @override
  Widget build(BuildContext context) {
    final today = controller.today!;
    return StreamBuilder<DateTime>(
      stream:
          Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now()),
      initialData: DateTime.now(),
      builder: (context, snapshot) {
        final now = snapshot.data ?? DateTime.now();
        final next = controller.nextPrayer(now.toUtc());
        return Container(
          margin: const EdgeInsets.only(bottom: 18),
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1D5947), Color(0xFF123D32)],
            ),
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                  color: AppColors.forest.withValues(alpha: .16),
                  blurRadius: 22,
                  offset: const Offset(0, 10)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.location_on_outlined,
                    color: Colors.white70, size: 17),
                const SizedBox(width: 5),
                Expanded(
                    child: Text(controller.locationLabel,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13))),
                Text(today.hijri.formatted,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
              const SizedBox(height: 22),
              Text(
                  next == null
                      ? 'Время намаза'
                      : 'Следующий намаз · ${next.prayer.titleRu}',
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 5),
              Text(
                  next == null
                      ? '--:--:--'
                      : formatHms(next.at.difference(now.toUtc())),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1)),
              const SizedBox(height: 15),
              Row(children: [
                const Icon(Icons.access_time,
                    color: AppColors.champagne, size: 16),
                const SizedBox(width: 6),
                Text(
                    '${pad2(now.hour)}:${pad2(now.minute)}:${pad2(now.second)}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                const Spacer(),
                Text('РАСПИСАНИЕ НА СЕГОДНЯ',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: .62),
                        fontSize: 9,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700)),
              ]),
            ],
          ),
        );
      },
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow(
      {required this.prayer, required this.time, required this.isNext});
  final Prayer prayer;
  final String time;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = !prayer.isObligatory;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isNext ? scheme.primaryContainer : null,
      child: ListTile(
        title: Text(
          prayer.titleRu,
          style: TextStyle(
            fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
            color: muted ? scheme.outline : null,
          ),
        ),
        trailing: Text(
          time,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: muted ? scheme.outline : null,
          ),
        ),
      ),
    );
  }
}

class _MonthView extends StatelessWidget {
  const _MonthView(this.c);
  final PrayerController c;

  @override
  Widget build(BuildContext context) {
    final days = c.monthDays;
    final obligatory = Prayer.values.where((p) => p.isObligatory).toList();
    final monthName = gregorianMonthsRu[c.shownMonth.month - 1];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('$monthName ${c.shownMonth.year}',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        if (c.loadingMonth) const LinearProgressIndicator(),
        if (!c.loadingMonth && days.isEmpty)
          const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Нет данных. Нажмите «Обновить».')),
        if (days.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 14,
              headingRowHeight: 40,
              dataRowMinHeight: 36,
              dataRowMaxHeight: 36,
              columns: [
                const DataColumn(label: Text('Дата')),
                for (final p in obligatory) DataColumn(label: Text(p.titleRu)),
              ],
              rows: [
                for (final d in days)
                  DataRow(cells: [
                    DataCell(Text('${pad2(d.date.day)}.${pad2(d.date.month)}')),
                    for (final p in obligatory)
                      DataCell(Text(d.times[p] ?? '--')),
                  ]),
              ],
            ),
          ),
      ],
    );
  }
}
