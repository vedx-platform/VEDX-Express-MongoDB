import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/core/storage/cache_storage.dart';

class CacheInterceptor extends Interceptor {
  /* =========================================================
     CACHE KEY (SESSION AWARE)
  ========================================================= */

  String _key(RequestOptions options) {
    final userId = AuthStorage.activeUserId ?? 'guest';
    final membershipId = AuthStorage.activeMembershipId ?? 'none';

    final path = options.uri.path.startsWith('/')
        ? options.uri.path
        : '/${options.uri.path}';

    return '$userId::$membershipId::${CacheStorage.buildKey(path, options.queryParameters)}';
  }

  /* =========================================================
     REQUEST — attach ETag for conditional GET
  ========================================================= */

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Only cache GET requests
    if (options.method.toUpperCase() != 'GET') {
      return handler.next(options);
    }

    final forceRefresh = options.extra['forceRefresh'] == true;

    if (!forceRefresh) {
      final eTag = CacheStorage.getETag(_key(options));
      if (eTag != null) {
        options.headers['If-None-Match'] = eTag;
      }
    }

    handler.next(options);
  }

  /* =========================================================
     RESPONSE — persist cache for successful GETs
  ========================================================= */

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    // Only cache successful GET responses
    if (response.requestOptions.method.toUpperCase() == 'GET' &&
        response.statusCode == 200) {
      final body = response.data;

      if (body is Map && body['success'] == true) {
        await CacheStorage.save(
          _key(response.requestOptions),
          body['data'],
          eTag: response.headers.value('etag'),
        );
      }
    }

    handler.next(response);
  }

  /* =========================================================
     ERROR → CACHE FALLBACK
  ========================================================= */

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;

    // Only serve cache fallback for GET requests
    if (options.method.toUpperCase() != 'GET') {
      return handler.next(err);
    }

    final key = _key(options);

    /* ------------------ 304 → CACHE ------------------ */
    if (err.response?.statusCode == 304) {
      final cached = CacheStorage.get(key);
      if (cached != null) {
        final response = Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'success': true,
            'message': 'From cache',
            'data': cached,
            'statusCode': 200,
          },
        );

        _logCachedResponse(response, source: 'ETAG / 304');
        return handler.resolve(response);
      }
    }

    /* ------------------ OFFLINE → CACHE ------------------ */
    final isOffline =
        err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout;

    if (isOffline) {
      final cached = CacheStorage.get(key);
      if (cached != null) {
        final response = Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'success': true,
            'message': 'Offline cache',
            'data': cached,
            'statusCode': 200,
          },
        );

        _logCachedResponse(response, source: 'OFFLINE');
        return handler.resolve(response);
      }
    }

    handler.next(err);
  }

  /* =========================================================
     DEBUG LOG
  ========================================================= */

  void _logCachedResponse(Response response, {required String source}) {
    if (!kDebugMode) return;

    debugPrint('');
    debugPrint('╔╣ Response (CACHED) ║ $source');
    debugPrint(
      '║ ${response.requestOptions.method} '
      '${response.requestOptions.uri}',
    );
    debugPrint(
      '╠═══════════════════════════════════════════════════════════════',
    );
    debugPrint('║ Body');
    debugPrint('║ ${response.data}');
    debugPrint(
      '╚═══════════════════════════════════════════════════════════════',
    );
  }
}
