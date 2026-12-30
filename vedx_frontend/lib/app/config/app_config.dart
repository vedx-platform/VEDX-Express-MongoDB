import 'package:flutter/foundation.dart';

/// Single source of truth for global application metadata and configuration.
class AppConfig {
  AppConfig._();

  /// Application Details
  static const String appName = "VEDX";
  static const String appVersion = "1.0.0";
  static const String appAuthor = "VEDX Team";

  /// Logging Configuration
  static bool get enableLogging => kDebugMode;

  /// External Integrations Configuration
  static const String firebaseProjectId = "vedx-app";
  static const String sentryDsn = "";
}
