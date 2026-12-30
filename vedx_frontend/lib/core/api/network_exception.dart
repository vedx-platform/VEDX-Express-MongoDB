import 'package:dio/dio.dart';

/// Base abstract class for all network-level exceptions.
abstract class NetworkException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;
  final dynamic details;

  const NetworkException({
    required this.message,
    this.statusCode,
    this.code,
    this.details,
  });

  @override
  String toString() => message;

  /// Factory converter from [DioException] to strongly-typed [NetworkException].
  factory NetworkException.fromDioError(DioException error) {
    final response = error.response;
    final status = response?.statusCode;
    final data = response?.data;

    String message = error.message ?? 'A network error occurred';
    String? code;
    dynamic details;

    if (data is Map<String, dynamic>) {
      if (data['message'] != null) {
        message = data['message'].toString();
      }
      if (data['code'] != null) {
        code = data['code'].toString();
      }
      details = data['errors'] ?? data['details'];
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return OfflineException(
        message:
            'No internet connection or server timeout. Please check your network.',
        statusCode: status,
      );
    }

    switch (status) {
      case 400:
      case 422:
        Map<String, List<String>> validationErrors = {};
        if (details is Map) {
          details.forEach((key, val) {
            if (val is List) {
              validationErrors[key.toString()] = val
                  .map((e) => e.toString())
                  .toList();
            } else if (val != null) {
              validationErrors[key.toString()] = [val.toString()];
            }
          });
        }
        return ValidationException(
          message: message,
          statusCode: status,
          code: code,
          errors: validationErrors,
          details: details,
        );
      case 401:
        return UnauthorizedException(
          message: message.isNotEmpty
              ? message
              : 'Unauthorized access. Please login again.',
          statusCode: 401,
          code: code,
          details: details,
        );
      case 403:
        return ForbiddenException(
          message: message.isNotEmpty
              ? message
              : 'You do not have permission to perform this action.',
          statusCode: 403,
          code: code,
          details: details,
        );
      case 404:
        return NotFoundException(
          message: message.isNotEmpty
              ? message
              : 'Requested resource was not found.',
          statusCode: 404,
          code: code,
          details: details,
        );
      case 429:
        return TooManyRequestsException(
          message: message.isNotEmpty
              ? message
              : 'Too many requests. Please slow down and try again later.',
          statusCode: 429,
          code: code,
          details: details,
        );
      default:
        if (status != null && status >= 500) {
          return ServerException(
            message: message.isNotEmpty
                ? message
                : 'Server error occurred ($status). Please try again later.',
            statusCode: status,
            code: code,
            details: details,
          );
        }
        return UnknownNetworkException(
          message: message,
          statusCode: status ?? 500,
          code: code,
          details: details,
        );
    }
  }
}

/// 401 Unauthorized Exception
class UnauthorizedException extends NetworkException {
  const UnauthorizedException({
    required super.message,
    super.statusCode = 401,
    super.code,
    super.details,
  });
}

/// 403 Forbidden Exception
class ForbiddenException extends NetworkException {
  const ForbiddenException({
    required super.message,
    super.statusCode = 403,
    super.code,
    super.details,
  });
}

/// 404 Not Found Exception
class NotFoundException extends NetworkException {
  const NotFoundException({
    required super.message,
    super.statusCode = 404,
    super.code,
    super.details,
  });
}

/// 400 / 422 Validation Exception
class ValidationException extends NetworkException {
  final Map<String, List<String>> errors;

  const ValidationException({
    required super.message,
    super.statusCode,
    super.code,
    this.errors = const {},
    super.details,
  });
}

/// 429 Too Many Requests (Rate Limiting) Exception
class TooManyRequestsException extends NetworkException {
  const TooManyRequestsException({
    required super.message,
    super.statusCode = 429,
    super.code,
    super.details,
  });
}

/// 500+ Internal Server Error Exception
class ServerException extends NetworkException {
  const ServerException({
    required super.message,
    super.statusCode,
    super.code,
    super.details,
  });
}

/// Offline / Connection Timeout Exception
class OfflineException extends NetworkException {
  const OfflineException({
    required super.message,
    super.statusCode,
    super.code,
    super.details,
  });
}

/// Unknown / Generic Network Exception
class UnknownNetworkException extends NetworkException {
  const UnknownNetworkException({
    required super.message,
    super.statusCode = 500,
    super.code,
    super.details,
  });
}
