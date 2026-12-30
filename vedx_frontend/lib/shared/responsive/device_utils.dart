import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Utilities for checking hardware/platform target devices
class DeviceUtils {
  DeviceUtils._();

  /// Returns true if the app is running in a web browser
  static bool get isWeb => kIsWeb;

  /// Returns true if the platform is Android
  static bool get isAndroid => !kIsWeb && Platform.isAndroid;

  /// Returns true if the platform is iOS
  static bool get isIOS => !kIsWeb && Platform.isIOS;

  /// Returns true if the platform is Windows
  static bool get isWindows => !kIsWeb && Platform.isWindows;

  /// Returns true if the platform is macOS
  static bool get isMacOS => !kIsWeb && Platform.isMacOS;

  /// Returns true if the platform is Linux
  static bool get isLinux => !kIsWeb && Platform.isLinux;

  /// Returns true if mobile operating systems (Android, iOS)
  static bool get isMobilePlatform => isAndroid || isIOS;

  /// Returns true if desktop operating systems (Windows, macOS, Linux)
  static bool get isDesktopPlatform => isWindows || isMacOS || isLinux;
}
