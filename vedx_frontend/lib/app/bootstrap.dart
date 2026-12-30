import 'dart:io';

import 'package:flutter/material.dart';
import 'package:freerasp/freerasp.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/core/api/api_client.dart';
import 'package:vedx_frontend/core/services/network_service.dart';
import 'package:vedx_frontend/core/services/notification_service.dart';
import 'package:vedx_frontend/core/socket/socket_service.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/core/storage/hive_service.dart';
import 'package:vedx_frontend/features/downloads/services/download_service.dart';
import 'package:vedx_frontend/features/theme/presentation/controllers/theme_controller.dart';
import 'package:vedx_frontend/shared/utils/app_logger.dart';

/// Centralized application bootstrap orchestrator.
class AppBootstrap {
  AppBootstrap._();

  /// Critical synchronous/asynchronous startup tasks required before runApp.
  static Future<void> initCritical() async {
    WidgetsFlutterBinding.ensureInitialized();

    await Future.wait([HiveService.initCritical()]);

    Get.put<ThemeController>(ThemeController(), permanent: true);
    ApiClient.initSync();
  }

  /// Deferred background tasks executed post first frame.
  static void initDeferred() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        if (Platform.isAndroid || Platform.isIOS) {
          // 🔒 Screen Protection (Prevent screenshots & background viewing)
          try {
            // await ScreenProtector.protectDataLeakageWithBlur();//TODO Uncomment in production
            // await ScreenProtector.preventScreenshotOn();
          } catch (e) {
            AppLogger.error("Failed to initialize ScreenProtector: $e");
          }

          // 🔒 Runtime Application Self-Protection (RASP)
          try {
            // NOTE: Replace with real hashes and IDs before production release
            final raspConfig = TalsecConfig(
              androidConfig: AndroidConfig(
                packageName: 'com.vedx.vedx_frontend',
                // TODO: Update signingCertHashes with the actual SHA-256 base64 hash of your signing certificate.
                signingCertHashes: ['YOUR_SHA256_BASE64_HASH_HERE'],
              ),
              iosConfig: IOSConfig(
                // TODO: Update bundleIds if different from the default.
                bundleIds: ['com.vedx.vedxFrontend'],
                // TODO: Update teamId with your Apple Developer Team ID.
                teamId: 'YOUR_TEAM_ID_HERE',
              ),
              // TODO: Update watcherMail with your security contact email.
              watcherMail: 'security@vedx.com',
              // TODO: Change isProd to true before building the release version.
              isProd: false, // Set to true in production
            );

            final raspCallback = ThreatCallback(
              onAppIntegrity: () =>
                  AppLogger.error("RASP: App Integrity Threat!"),
              onObfuscationIssues: () =>
                  AppLogger.error("RASP: Obfuscation Issue!"),
              onDebug: () => AppLogger.warn("RASP: Debugger attached!"),
              onDeviceBinding: () =>
                  AppLogger.error("RASP: Device Binding Threat!"),
              onDeviceID: () => AppLogger.error("RASP: Device ID Threat!"),
              onHooks: () => AppLogger.error("RASP: Hooking Threat!"),
              onPasscode: () => AppLogger.warn("RASP: Passcode not set!"),
              onSecureHardwareNotAvailable: () =>
                  AppLogger.warn("RASP: Secure Hardware unavailable"),
              onSimulator: () => AppLogger.warn("RASP: Simulator detected!"),
              onUnofficialStore: () =>
                  AppLogger.warn("RASP: Unofficial Store!"),
            );

            Talsec.instance.attachListener(raspCallback);
            await Talsec.instance.start(raspConfig);
          } catch (e) {
            AppLogger.error("Failed to initialize Talsec: $e");
          }
        }
      } catch (e) {
        AppLogger.error("Failed to run platform guard checks: $e");
      }

      // Initialize cross-platform deferred services
      try {
        await NetworkService.init();
      } catch (e) {
        AppLogger.error("Failed to initialize NetworkService: $e");
      }

      try {
        await NotificationService.init();
      } catch (e) {
        AppLogger.error("Failed to initialize NotificationService: $e");
      }

      try {
        await HiveService.initNonCritical();
        // Load persistent state loading task history only after Hive non-critical boxes are open
        await DownloadService.instance.init();
      } catch (e) {
        AppLogger.error(
          "Failed to initialize Hive non-critical/DownloadService: $e",
        );
      }

      try {
        final bool hasSession = AuthStorage.hasValidSession();
        if (hasSession) {
          SocketService.instance.connect();
        }
      } catch (e) {
        AppLogger.error("Failed to establish Socket connection: $e");
      }
    });
  }
}
