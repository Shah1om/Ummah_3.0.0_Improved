import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/qibla_controller.dart';
import '../widgets/common.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<QiblaController>().start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<QiblaController>();
    final scheme = Theme.of(context).colorScheme;
    final rotation = c.rotationToQibla;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Кибла'),
        actions: [
          IconButton(
              tooltip: 'Обновить',
              icon: const Icon(Icons.refresh),
              onPressed: c.start)
        ],
      ),
      body: c.loading && c.qibla == null
          ? Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              Text(c.status),
            ]))
          : c.qibla == null
              ? ErrorView(message: c.status, onRetry: c.start)
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(c.status,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.outline)),
                    const SizedBox(height: 8),
                    Text(
                      'Направление на Каабу: ${c.qibla!.toStringAsFixed(1)}°',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 20),
                    Center(
                        child:
                            _Compass(qibla: rotation ?? 0, heading: c.heading)),
                    const SizedBox(height: 16),
                    Text(
                      _hint(rotation),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: rotation != null && rotation.abs() < 5
                            ? Colors.green[700]
                            : scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (!c.compassAvailable)
                      const InfoCard(
                          child: Text(
                              'На этом устройстве нет компаса. Направление указано относительно севера.')),
                    if (c.lowAccuracy)
                      const InfoCard(
                          child: Text(
                              'Низкая точность компаса: покрутите телефон восьмёркой в воздухе.')),
                    if (c.declination == null)
                      const InfoCard(
                        child: Text(
                            'Без интернета точность направления может быть немного ниже.'),
                      ),
                  ],
                ),
    );
  }

  String _hint(double? rotation) {
    if (rotation == null) return '';
    if (rotation.abs() < 5) return '✓ Вы смотрите на Киблу';
    final side = rotation > 0 ? 'вправо' : 'влево';
    return 'Поверните телефон на ${rotation.abs().toStringAsFixed(0)}° $side';
  }
}

class _Compass extends StatelessWidget {
  const _Compass({required this.qibla, required this.heading});

  final double qibla;
  final double? heading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const size = 280.0;
    // Стрелка на Киблу: относительный поворот. Метка «N» — поворот на -курс, чтобы север оставался на месте.
    final northAngle = heading == null ? 0.0 : -heading! * math.pi / 180;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: scheme.outlineVariant, width: 2),
              color: scheme.surface,
            ),
          ),
          Transform.rotate(
            angle: northAngle,
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('N',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: scheme.error)),
              ),
            ),
          ),
          Transform.rotate(
            angle: qibla * math.pi / 180,
            child: Icon(Icons.navigation, size: 200, color: scheme.primary),
          ),
          Icon(Icons.mosque, size: 44, color: scheme.tertiary),
        ],
      ),
    );
  }
}
