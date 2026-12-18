import 'package:http/http.dart' as http;

import '../core/config.dart';
import 'api_client.dart';
import 'models.dart';

/// Мечети из OpenStreetMap через Overpass API.
class OverpassApi {
  OverpassApi(this._client);
  final http.Client _client;

  // Кэш на 30 минут: при повторном открытии экрана в той же точке запрос не повторяется.
  final _cache = <String, ({DateTime at, List<Mosque> data})>{};

  Future<List<Mosque>> mosquesAround(double lat, double lon, {int radiusM = mosqueSearchRadiusM}) async {
    final key = '${lat.toStringAsFixed(2)}_${lon.toStringAsFixed(2)}_$radiusM';
    final hit = _cache[key];
    if (hit != null && DateTime.now().difference(hit.at) < const Duration(minutes: 30)) {
      return hit.data;
    }
    final result = await _fetch(lat, lon, radiusM);
    _cache[key] = (at: DateTime.now(), data: result);
    return result;
  }

  Future<List<Mosque>> _fetch(double lat, double lon, int radiusM) async {
    final query = '''
[out:json][timeout:25];
(
  node["amenity"="place_of_worship"]["religion"="muslim"](around:$radiusM,$lat,$lon);
  way["amenity"="place_of_worship"]["religion"="muslim"](around:$radiusM,$lat,$lon);
);
out center 200;
''';
    final json = await postForm(
      _client,
      Uri.https(ApiHosts.overpass, '/api/interpreter'),
      {'data': query},
      headers: {
        // Overpass API начал отклонять стандартные User-Agent с ответом 406.
        // Указываем постоянный идентификатор приложения и ссылку на проект.
        'User-Agent': 'Ummah/3.0 (+https://github.com/Shah1om/Ummah_3.0.0_Improved)',
      },
    );
    final elements = (json as Map<String, dynamic>)['elements'] as List? ?? const [];

    final result = <Mosque>[];
    for (final raw in elements) {
      final e = raw as Map<String, dynamic>;
      final center = e['type'] == 'node' ? e : e['center'] as Map<String, dynamic>?;
      if (center == null) continue;
      final tags = (e['tags'] as Map<String, dynamic>?) ?? const {};
      final name = (tags['name'] ?? tags['name:ru'] ?? 'Мечеть') as String;
      final street = tags['addr:street'] as String?;
      final house = tags['addr:housenumber'] as String?;
      final address = [street, house].whereType<String>().join(', ');
      result.add(Mosque(
        id: 'osm_${e['type']}_${e['id']}',
        name: name,
        lat: (center['lat'] as num).toDouble(),
        lon: (center['lon'] as num).toDouble(),
        address: address.isEmpty ? null : address,
        note: tags['opening_hours'] as String?,
      ));
    }
    return result;
  }
}
