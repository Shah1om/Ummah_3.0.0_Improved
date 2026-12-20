import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import 'api_client.dart';
import 'disk_cache.dart';
import 'models.dart';

/// Static OpenStreetMap mosque tiles published by Huzur Vakti.
/// Each tile covers 0.25° × 0.25° and has the shape {"m": [[lat, lon, name], ...]}.
/// Data is ODbL 1.0; attribution is shown in the mosque screen.
class MosqueTilesApi {
  MosqueTilesApi(this._client, {DiskCache? cache})
      : _cache = cache ?? DiskCache();

  final http.Client _client;
  final DiskCache _cache;

  static const _baseUrl = 'https://huzurvakti.github.io/camiler';
  static const _tileTtl = Duration(days: 7);
  static const _timeout = Duration(seconds: 12);

  Future<List<Mosque>> mosquesAround(
    double lat,
    double lon, {
    int radiusM = 20000,
  }) async {
    if (!lat.isFinite ||
        !lon.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lon < -180 ||
        lon > 180) {
      throw const ApiException(
        'Некорректные координаты для поиска мечетей.',
      );
    }

    if (radiusM <= 0 || radiusM > 100000) {
      throw RangeError.range(radiusM, 1, 100000, 'radiusM');
    }

    final latDelta = radiusM / 111320.0;
    final cosLat = math.cos(lat * math.pi / 180).abs().clamp(0.1, 1.0);
    final lonDelta = radiusM / (111320.0 * cosLat);

    final minY = ((lat - latDelta).clamp(-90.0, 90.0) * 4).floor();
    final maxY = ((lat + latDelta).clamp(-90.0, 90.0) * 4).floor();
    final minX = ((lon - lonDelta).clamp(-180.0, 180.0) * 4).floor();
    final maxX = ((lon + lonDelta).clamp(-180.0, 180.0) * 4).floor();

    final keys = <(int, int)>[
      for (var y = minY; y <= maxY; y++)
        for (var x = minX; x <= maxX; x++) (y, x),
    ];

    if (keys.length > 100) {
      throw const ApiException(
        'Слишком большая область поиска мечетей.',
      );
    }

    final tileResults = <List<Mosque>?>[];

    // Ограничиваем параллельные запросы, чтобы не создавать
    // чрезмерную нагрузку на CDN.
    for (var start = 0; start < keys.length; start += 4) {
      final batch = keys.skip(start).take(4);

      tileResults.addAll(
        await Future.wait(
          batch.map((key) => _loadTile(key.$1, key.$2)),
        ),
      );
    }

    if (tileResults.every((tile) => tile == null)) {
      throw const ApiException(
        'База мечетей временно недоступна.',
      );
    }

    final unique = <String, Mosque>{};

    for (final tile in tileResults.whereType<List<Mosque>>()) {
      for (final mosque in tile) {
        if (mosque.distanceFrom(lat, lon) <= radiusM) {
          unique['${mosque.lat.toStringAsFixed(5)}:${mosque.lon.toStringAsFixed(5)}'] =
              mosque;
        }
      }
    }

    final result = unique.values.toList()
      ..sort(
        (a, b) => a.distanceFrom(lat, lon).compareTo(
              b.distanceFrom(lat, lon),
            ),
      );

    return result;
  }

  /// null означает сетевую или серверную ошибку.
  /// Пустой список означает корректно пустой тайл (HTTP 404).
  Future<List<Mosque>?> _loadTile(int y, int x) async {
    final cacheKey = 'mosque_tile_${y}_$x';

    final cached = await _cache.read(
      cacheKey,
      ttl: _tileTtl,
    );

    if (cached is List) {
      try {
        return cached
            .map(
              (item) => Mosque(
                id: item['id'] as String,
                name: item['name'] as String,
                lat: (item['lat'] as num).toDouble(),
                lon: (item['lon'] as num).toDouble(),
              ),
            )
            .toList();
      } catch (_) {
        // Повреждённый кэш будет заменён свежим ответом.
      }
    }

    try {
      final uri = Uri.parse('$_baseUrl/t/${y}_$x.json');

      final response = await _client.get(
        uri,
        headers: const {
          'Accept': 'application/json',
          'User-Agent':
              'Ummah/3.0 (+https://github.com/Shah1om/Ummah_3.0.0_Improved)',
        },
      ).timeout(_timeout);

      if (response.statusCode == 404) {
        await _cache.write(
          cacheKey,
          <Map<String, Object>>[],
        );

        return <Mosque>[];
      }

      if (response.statusCode != 200) {
        return null;
      }

      final decoded = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (decoded is! Map<String, dynamic> || decoded['m'] is! List) {
        return null;
      }

      final mosques = <Mosque>[];

      for (final row in decoded['m'] as List) {
        if (row is! List ||
            row.length < 3 ||
            row[0] is! num ||
            row[1] is! num) {
          continue;
        }

        final mosqueLat = (row[0] as num).toDouble();
        final mosqueLon = (row[1] as num).toDouble();
        final rawName = row[2]?.toString().trim() ?? '';

        if (!mosqueLat.isFinite ||
            !mosqueLon.isFinite ||
            mosqueLat < -90 ||
            mosqueLat > 90 ||
            mosqueLon < -180 ||
            mosqueLon > 180) {
          continue;
        }

        mosques.add(
          Mosque(
            id: 'huzur_${mosqueLat.toStringAsFixed(5)}_'
                '${mosqueLon.toStringAsFixed(5)}',
            name: rawName.isEmpty ? 'Мечеть' : rawName,
            lat: mosqueLat,
            lon: mosqueLon,
          ),
        );
      }

      await _cache.write(
        cacheKey,
        [
          for (final mosque in mosques)
            {
              'id': mosque.id,
              'name': mosque.name,
              'lat': mosque.lat,
              'lon': mosque.lon,
            },
        ],
      );

      return mosques;
    } catch (_) {
      return null;
    }
  }
}
