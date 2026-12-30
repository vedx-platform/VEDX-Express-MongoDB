import 'package:vedx_frontend/core/socket/socket_service.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/core/storage/cache_storage.dart';
import 'package:vedx_frontend/shared/utils/app_logger.dart';

/// Pure infrastructure service for managing session lifecycle and storage cleanup.
/// Does NOT perform UI notifications or direct route navigation.
class SessionService {
  SessionService._();

  static bool _isHandlingRevocation = false;

  /// Cleans up current session state and returns whether another account is available to switch to.
  static Future<bool> revokeSession() async {
    if (_isHandlingRevocation) return false;
    _isHandlingRevocation = true;

    try {
      AppLogger.warn(
        "🔒 SessionService: Revoking active session and clearing state...",
      );

      final currentUserId = AuthStorage.activeUserId;
      if (currentUserId != null) {
        await AuthStorage.removeAccount(currentUserId);
      } else {
        await AuthStorage.clearAll();
      }

      await CacheStorage.clear();
      SocketService.instance.disconnect();

      if (AuthStorage.accounts.isNotEmpty) {
        final nextAccount = AuthStorage.accounts.values.first;
        await AuthStorage.setActiveAccount(nextAccount.userId);
        return true;
      }
      return false;
    } catch (e) {
      AppLogger.error("Error during session revocation: $e");
      return false;
    } finally {
      _isHandlingRevocation = false;
    }
  }

  /// Handles local state cleanup for logout.
  static Future<bool> logout() async {
    try {
      final currentUserId = AuthStorage.activeUserId;
      if (currentUserId != null) {
        await AuthStorage.removeAccount(currentUserId);
      } else {
        await AuthStorage.clearAll();
      }

      await CacheStorage.clear();
      SocketService.instance.disconnect();

      if (AuthStorage.accounts.isNotEmpty) {
        final nextAccount = AuthStorage.accounts.values.first;
        await AuthStorage.setActiveAccount(nextAccount.userId);
        return true;
      }
      return false;
    } catch (e) {
      AppLogger.error("Logout error: $e");
      return false;
    }
  }
}
