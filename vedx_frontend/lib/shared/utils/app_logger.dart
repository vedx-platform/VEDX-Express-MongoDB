import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

class _SecureFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) {
    // Only allow logging in debug mode to prevent sensitive data leaks in release builds
    return kDebugMode;
  }
}

class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger(
    filter: _SecureFilter(),
    printer: PrettyPrinter(
      methodCount: 3,
      errorMethodCount: 8,
      lineLength: 100,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.none,
    ),
  );

  /// Logs detailed information useful during development.
  static void debug(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  /// Logs general application events.
  static void info(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    _logger.i(message, error: error, stackTrace: stackTrace);
  }

  /// Logs potentially problematic situations that do not stop execution.
  static void warn(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  /// Logs errors and optionally includes the original exception and stack trace.
  static void error(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  /// Logs severe/fatal application failures.
  static void fatal(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }

  /// Logs verbose information.
  static void verbose(
    dynamic message, {
    dynamic error,
    StackTrace? stackTrace,
  }) {
    _logger.t(message, error: error, stackTrace: stackTrace);
  }
}
