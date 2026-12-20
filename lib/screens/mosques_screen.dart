import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/geo.dart';
import '../data/models.dart';
import '../state/mosques_controller.dart';
import '../widgets/common.dart';

class MosquesScreen extends StatefulWidget {
  const MosquesScreen({super.key});

  @override
  State<MosquesScreen> createState() => _MosquesScreenState();
}

class _MosquesScreenState extends State<MosquesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MosquesController>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<MosquesController>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мечети рядом'),
        actions: [
          IconButton(
              tooltip: 'Обновить',
              icon: const Icon(Icons.refresh),
              onPressed: c.load)
        ],
      ),
      body: RefreshIndicator(
        onRefresh: c.load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (c.loading) const LinearProgressIndicator(),
            if (c.locationLabel.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('Поиск от: ${c.locationLabel}',
                    style: TextStyle(color: scheme.outline)),
              ),
            if (c.notice != null) InfoCard(child: Text(c.notice!)),
            if (!c.loading && c.mosques.isEmpty && c.notice == null)
              const Padding(
                  padding: EdgeInsets.all(24),
                  child:
                      Text('Мечети не найдены', textAlign: TextAlign.center)),
            for (final m in c.mosques)
              _MosqueCard(mosque: m, distance: c.distanceTo(m)),
            const SizedBox(height: 8),
            Text(
              c.fromMosqueTiles
                  ? 'Данные: Huzur Vakti · OpenStreetMap contributors (ODbL 1.0). Часы работы уточняйте в самой мечети.'
                  : c.fromOpenStreetMap
                      ? 'Данные: OpenStreetMap. Часы работы и время намаза уточняйте в самой мечети.'
                      : 'Проверенный локальный список. Часы работы уточняйте в мечети.',
              style: TextStyle(fontSize: 12, color: scheme.outline),
            ),
          ],
        ),
      ),
    );
  }
}

class _MosqueCard extends StatelessWidget {
  const _MosqueCard({required this.mosque, required this.distance});

  final Mosque mosque;
  final double? distance;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(Icons.mosque, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(mosque.name,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
            ],
          ),
          if (mosque.address != null) ...[
            const SizedBox(height: 6),
            Text(mosque.address!, style: TextStyle(color: scheme.outline)),
          ],
          if (mosque.hazrat != null) Text('Хазрат: ${mosque.hazrat}'),
          if (mosque.note != null)
            Text('Часы (OSM): ${mosque.note}',
                style: TextStyle(color: scheme.outline)),
          if (distance != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('≈ ${formatDistance(distance!)} по прямой',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.directions),
              label: const Text('Маршрут'),
              onPressed: () => _showRouteSheet(context, mosque),
            ),
          ),
        ],
      ),
    );
  }

  void _showRouteSheet(BuildContext context, Mosque m) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.map),
              title: const Text('Google Карты'),
              onTap: () {
                Navigator.pop(ctx);
                openExternalUrl(context,
                    'https://www.google.com/maps/dir/?api=1&destination=${m.lat},${m.lon}&travelmode=driving');
              },
            ),
            ListTile(
              leading: const Icon(Icons.alt_route),
              title: const Text('2GIS'),
              onTap: () {
                Navigator.pop(ctx);
                openExternalUrl(context,
                    'https://2gis.ru/routeSearch/rsType/car/to/${m.lon},${m.lat}');
              },
            ),
            ListTile(
              leading: const Icon(Icons.place),
              title: const Text('Яндекс Карты'),
              onTap: () {
                Navigator.pop(ctx);
                openExternalUrl(context,
                    'https://yandex.ru/maps/?rtext=~${m.lat},${m.lon}&rtt=auto');
              },
            ),
          ],
        ),
      ),
    );
  }
}
