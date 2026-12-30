import 'package:vedx_frontend/core/storage/hive_service.dart';

class CacheStorage {
  static Future<void> save(String key, dynamic data, {String? eTag}) =>
      HiveService.write(HiveService.cacheBox, key, {
        'data': data,
        'etag': eTag,
        'updatedAt': DateTime.now().toIso8601String(),
      });

  static dynamic get(String key) =>
      HiveService.read(HiveService.cacheBox, key)?['data'];

  static String? getETag(String key) =>
      HiveService.read(HiveService.cacheBox, key)?['etag'];

  static String buildKey(String path, Map<String, dynamic>? params) {
    if (params == null || params.isEmpty) return path;

    final sorted = params.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final query = sorted
        .map(
          (e) =>
              '${Uri.encodeQueryComponent(e.key)}='
              '${Uri.encodeQueryComponent(e.value.toString())}',
        )
        .join('&');

    return '$path?$query';
  }

  static Future<void> clear() => HiveService.clearBox(HiveService.cacheBox);
}
