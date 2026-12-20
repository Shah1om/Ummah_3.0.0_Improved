import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Ограниченный файловый JSON-кэш.
/// Поддерживает старый формат записей, TTL и ограничение суммарного размера.
class DiskCache {
  DiskCache(
      {this.maxBytes = 20 * 1024 * 1024,
      this.defaultTtl = const Duration(days: 30)});

  final int maxBytes;
  final Duration defaultTtl;
  Directory? _dir;

  Future<File> _file(String key) async {
    _dir ??=
        Directory('${(await getApplicationSupportDirectory()).path}/cache');
    if (!await _dir!.exists()) await _dir!.create(recursive: true);
    final safe = key.replaceAll(RegExp(r'[^a-zA-Z0-9_.-]'), '_');
    return File('${_dir!.path}/$safe.json');
  }

  Future<dynamic> read(String key, {Duration? ttl}) async {
    try {
      final file = await _file(key);
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      // Совместимость со старым форматом: срок жизни отсчитываем от времени файла.
      if (!(decoded is Map && decoded.containsKey('_ummahCacheVersion'))) {
        final modified = await file.lastModified();
        if (DateTime.now().difference(modified) > (ttl ?? defaultTtl)) {
          await file.delete();
          return null;
        }
      }
      if (decoded is Map && decoded.containsKey('_ummahCacheVersion')) {
        final cachedAt =
            DateTime.tryParse(decoded['cachedAt'] as String? ?? '');
        final effectiveTtl = ttl ?? defaultTtl;
        if (cachedAt == null ||
            DateTime.now().difference(cachedAt) > effectiveTtl) {
          await file.delete();
          return null;
        }
        return decoded['data'];
      }
      return decoded;
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String key, Object value) async {
    try {
      final file = await _file(key);
      final envelope = <String, Object>{
        '_ummahCacheVersion': 1,
        'cachedAt': DateTime.now().toIso8601String(),
        'data': value,
      };
      await file.writeAsString(jsonEncode(envelope), flush: true);
      await _enforceLimit();
    } catch (_) {
      // Кэш необязателен: ошибка записи не должна ломать пользовательский сценарий.
    }
  }

  Future<void> _enforceLimit() async {
    final dir = _dir;
    if (dir == null || !await dir.exists()) return;
    final files = <File>[];
    var total = 0;
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File || !entity.path.endsWith('.json')) continue;
      files.add(entity);
      try {
        total += await entity.length();
      } catch (_) {}
    }
    if (total <= maxBytes) return;
    files.sort((a, b) {
      final aTime = a.statSync().modified;
      final bTime = b.statSync().modified;
      return aTime.compareTo(bTime);
    });
    for (final file in files) {
      if (total <= maxBytes) break;
      try {
        final size = await file.length();
        await file.delete();
        total -= size;
      } catch (_) {}
    }
  }
}
