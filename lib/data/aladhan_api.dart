import 'package:http/http.dart' as http;

import '../core/config.dart';
import '../core/geo.dart';
import 'api_client.dart';
import 'models.dart';

/// Клиент API aladhan: времена намаза на день и на месяц.
class AladhanApi {
  AladhanApi(this._client);
  final http.Client _client;

  Map<String, String> _params(GeoPoint point, PrayerCalcSettings s) => {
        'latitude': point.lat.toString(),
        'longitude': point.lon.toString(),
        'method': s.method.id.toString(),
        'school': s.school.toString(),
        'tune': s.tuneParam,
      };

  Future<PrayerDay> timings(
      DateTime date, GeoPoint point, PrayerCalcSettings s) async {
    final dmy = '${pad2(date.day)}-${pad2(date.month)}-${date.year}';
    final uri =
        Uri.https(ApiHosts.aladhan, '/v1/timings/$dmy', _params(point, s));
    final json = await getJson(_client, uri) as Map<String, dynamic>;
    return PrayerDay.fromAladhan(
      date: date,
      data: json['data'] as Map<String, dynamic>,
      utcOffsetHours: point.utcOffsetHours,
    );
  }

  Future<List<PrayerDay>> month(
      int year, int month, GeoPoint point, PrayerCalcSettings s) async {
    final uri = Uri.https(
        ApiHosts.aladhan, '/v1/calendar/$year/$month', _params(point, s));
    final json = await getJson(_client, uri) as Map<String, dynamic>;
    final list = json['data'] as List;
    return list.map((raw) {
      final data = raw as Map<String, dynamic>;
      final gregorian = (data['date'] as Map<String, dynamic>)['gregorian']
          as Map<String, dynamic>;
      final date =
          DateTime(year, month, int.parse(gregorian['day'].toString()));
      return PrayerDay.fromAladhan(
          date: date, data: data, utcOffsetHours: point.utcOffsetHours);
    }).toList();
  }
}
