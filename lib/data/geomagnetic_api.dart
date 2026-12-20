import 'package:http/http.dart' as http;

import '../core/config.dart';
import 'api_client.dart';

/// Магнитное склонение в градусах (положительное — восток) из NOAA.
/// Нужно, чтобы кибла показывала истинное, а не магнитное направление.
class GeomagneticApi {
  GeomagneticApi(this._client);
  final http.Client _client;

  Future<double?> declination(double lat, double lon) async {
    try {
      final uri = Uri.https(
          ApiHosts.noaa, '/geomag-web/calculators/calculateDeclination', {
        'lat1': lat.toStringAsFixed(4),
        'lon1': lon.toStringAsFixed(4),
        'key': noaaDeclinationKey,
        'resultFormat': 'json',
      });
      final json = await getJson(_client, uri);
      final list = (json as Map<String, dynamic>)['result'] as List;
      final value = (list.first as Map<String, dynamic>)['declination'];
      return (value as num?)?.toDouble();
    } catch (_) {
      return null;
    }
  }
}
