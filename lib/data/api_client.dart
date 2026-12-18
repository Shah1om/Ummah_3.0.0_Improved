import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// GET с таймаутом и нормальной обработкой UTF-8 (важно для кириллицы и арабского).
Future<dynamic> getJson(http.Client client, Uri uri, {Duration timeout = const Duration(seconds: 12)}) async {
  final http.Response response;
  try {
    response = await client.get(uri, headers: {'Accept': 'application/json'}).timeout(timeout);
  } catch (_) {
    throw const ApiException('Нет связи с сервером. Проверьте интернет.');
  }
  if (response.statusCode != 200) {
    throw ApiException('Сервер ответил ошибкой ${response.statusCode}.');
  }
  try {
    return jsonDecode(utf8.decode(response.bodyBytes));
  } catch (_) {
    throw const ApiException('Не удалось разобрать ответ сервера.');
  }
}

/// POST с form-data (нужен для Overpass API).
Future<dynamic> postForm(
  http.Client client,
  Uri uri,
  Map<String, String> body, {
  Duration timeout = const Duration(seconds: 25),
  Map<String, String> headers = const {},
}) async {
  final http.Response response;
  try {
    response = await client
        .post(
          uri,
          body: body,
          headers: {
            'Accept': 'application/json',
            ...headers,
          },
        )
        .timeout(timeout);
  } catch (_) {
    throw const ApiException('Нет связи с сервером карт.');
  }
  if (response.statusCode != 200) {
    throw ApiException('Сервер карт ответил ошибкой ${response.statusCode}.');
  }
  try {
    return jsonDecode(utf8.decode(response.bodyBytes));
  } catch (_) {
    throw const ApiException('Сервер карт вернул некорректный ответ.');
  }
}
