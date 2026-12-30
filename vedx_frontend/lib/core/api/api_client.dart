import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:vedx_frontend/core/api/api_endpoints.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/api/interceptors/auth_interceptor.dart';
import 'package:vedx_frontend/core/api/interceptors/cache_interceptor.dart';
import 'package:vedx_frontend/core/api/interceptors/retry_interceptor.dart';
import 'package:vedx_frontend/core/api/network_exception.dart';

/// Central HTTP API Client wrapper powered by Dio.
///
/// Responsibilities:
/// - Executes HTTP requests (`get`, `post`, `put`, `patch`, `delete`).
/// - Manages interceptor stack (Retry → Cache → Auth → Logger).
/// - Unpacks standard server responses into [ApiResponse] or throws [NetworkException].
/// - Pure network engine: NO UI side-effects (e.g. no direct snackbar toasts).
class ApiClient {
  ApiClient._internal();

  /// 🔒 Singleton instance
  static final ApiClient instance = ApiClient._internal();

  late final Dio _dio;
  bool _initialized = false;

  Dio get dio {
    _ensureInitialized();
    return _dio;
  }

  /* =========================================================
     INITIALIZATION
  ========================================================= */

  static Future<void> init() async {
    instance._initSync();
  }

  static void initSync() {
    instance._initSync();
  }

  void _initSync() {
    if (_initialized) return;
    _initialized = true;

    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: const {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      ),
    );

    // Interceptor Order: Retry → Cache → Auth → Logger
    _dio.interceptors.addAll([
      RetryInterceptor(dio: _dio),
      CacheInterceptor(),
      AuthInterceptor(_dio),
      if (kDebugMode)
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          error: true,
        ),
    ]);

    // 🔒 Certificate Pinning Structure
    // TODO: Update this block to strictly pin your production SSL certificate hash.
    // Provide the SHA-256 hash or DER certificate bytes to validate securely.
    final SecurityContext context = SecurityContext(withTrustedRoots: true);

    _dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient(context: context);
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) {
              // Reject invalid certificates by default
              return false;
            };
        return client;
      },
    );
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError(
        'ApiClient not initialized. Call ApiClient.init() in main().',
      );
    }
  }

  /* =========================================================
     HTTP METHODS
  ========================================================= */

  /// GET Request
  Future<ApiResponse> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool forceRefresh = false,
    Options? options,
  }) async {
    return _safeCall(() {
      final opts = (options ?? Options()).copyWith(
        extra: {'forceRefresh': forceRefresh, ...?options?.extra},
      );
      return _dio.get(path, queryParameters: queryParameters, options: opts);
    });
  }

  /// POST Request
  Future<ApiResponse> post(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    return _safeCall(() => _dio.post(path, data: data, options: options));
  }

  /// PUT Request
  Future<ApiResponse> put(String path, {dynamic data, Options? options}) async {
    return _safeCall(() => _dio.put(path, data: data, options: options));
  }

  /// PATCH Request
  Future<ApiResponse> patch(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    return _safeCall(() => _dio.patch(path, data: data, options: options));
  }

  /// DELETE Request
  Future<ApiResponse> delete(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    return _safeCall(() => _dio.delete(path, data: data, options: options));
  }

  /* =========================================================
     INTERNAL EXECUTION & RESPONSE PARSING
  ========================================================= */

  Future<ApiResponse> _safeCall(Future<Response> Function() fn) async {
    _ensureInitialized();
    try {
      final response = await fn();
      return _parseResponse(response);
    } on DioException catch (e) {
      throw NetworkException.fromDioError(e);
    } catch (e) {
      if (e is NetworkException) rethrow;
      throw UnknownNetworkException(message: e.toString());
    }
  }

  ApiResponse _parseResponse(Response response) {
    final body = response.data;

    if (body is Map && body['success'] == true) {
      return ApiResponse.success(
        message: body['message']?.toString() ?? 'Success',
        data: body['data'],
        statusCode:
            (body['statusCode'] as num?)?.toInt() ?? response.statusCode ?? 200,
      );
    }

    if (body is Map) {
      final message = body['message']?.toString() ?? 'Request failed';
      final statusCode =
          (body['statusCode'] as num?)?.toInt() ?? response.statusCode ?? 400;

      if (statusCode == 401) {
        throw UnauthorizedException(message: message);
      } else if (statusCode == 403) {
        throw ForbiddenException(message: message);
      } else if (statusCode == 404) {
        throw NotFoundException(message: message);
      } else if (statusCode == 429) {
        throw TooManyRequestsException(message: message);
      } else if (statusCode == 400 || statusCode == 422) {
        throw ValidationException(message: message, statusCode: statusCode);
      } else {
        throw UnknownNetworkException(message: message, statusCode: statusCode);
      }
    }

    return ApiResponse.success(
      message: 'Success',
      data: body,
      statusCode: response.statusCode ?? 200,
    );
  }
}
