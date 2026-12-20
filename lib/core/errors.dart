import 'dart:async';

import 'package:http/http.dart' as http;

import '../data/api_client.dart';

/// Превращает технические ошибки в понятный пользователю текст.
/// Сами исключения и их детали в интерфейс не выводятся.
String userMessage(Object error) {
  if (error is ApiException) {
    return error.message;
  }

  if (error is TimeoutException) {
    return 'Сервер долго не отвечает. Попробуйте позже.';
  }

  if (error is http.ClientException) {
    return 'Нет связи с интернетом.';
  }

  return 'Что-то пошло не так. Попробуйте ещё раз.';
}
