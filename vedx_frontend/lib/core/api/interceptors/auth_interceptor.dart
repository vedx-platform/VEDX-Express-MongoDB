import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/core/api/api_endpoints.dart';
import 'package:vedx_frontend/core/services/session_service.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/utils/app_logger.dart';

class AuthInterceptor extends Interceptor {
  final Dio dio;

  AuthInterceptor(this.dio);

  /* =========================================================
     ROUTES
  ========================================================= */

  /// Routes that never carry an Authorization header.
  static final Set<String> publicRoutes = {
    ApiEndpoints.auth.completeRegistration,
    ApiEndpoints.auth.getLoginAccounts,
    ApiEndpoints.auth.loginWithPassword,
    ApiEndpoints.auth.resetPassword,
    ApiEndpoints.otp.send,
    ApiEndpoints.otp.verify,
    ApiEndpoints.otp.resend,
  };

  /// Routes that must include device identity headers.
  static final Set<String> _deviceRequiredRoutes = {
    ApiEndpoints.auth.loginWithPassword,
    ApiEndpoints.auth.switchMembership,
  };

  /// Cached user root path — avoids re-instantiating ApiEndpoints on every error.
  static final String _userRoot = ApiEndpoints.users.root;

  static bool isPublicRoute(String path) {
    return publicRoutes.any((r) => path.contains(r));
  }

  static bool _match(String path, Set<String> routes) {
    return routes.any((r) => path.contains(r));
  }

  /* =========================================================
     REQUEST
  ========================================================= */

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.path;

    // Device ID & Name (only on routes that need it)
    if (_match(path, _deviceRequiredRoutes)) {
      final deviceId = await AuthStorage.requireDeviceId;
      final deviceName = await AuthStorage.requireDeviceName;
      options.headers['x-device-id'] = deviceId;
      options.headers['x-device-name'] = deviceName;
      AppLogger.info(
        '📱 Interceptor: Attaching device headers to $path -> ID: $deviceId, Name: $deviceName',
      );
    }

    // Public routes — skip auth headers entirely
    if (_match(path, publicRoutes)) {
      return handler.next(options);
    }

    // Opaque session bearer token from active account
    final token = AuthStorage.token;

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    } else {
      AppLogger.warn(
        '🔑 Interceptor: Access token MISSING for protected route $path',
      );
    }

    handler.next(options);
  }

  /* =========================================================
     ERROR HANDLING
  ========================================================= */

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final req = err.requestOptions;
    final status = err.response?.statusCode;

    // Public routes — pass through without any auth logic
    if (_match(req.path, publicRoutes)) {
      return handler.next(err);
    }

    // 401 Unauthorized — Session invalid / expired / evicted
    if (status == 401) {
      AppLogger.error(
        '🔑 401 Unauthorized on ${req.path}: Session invalid or evicted.',
      );
      await _forceLogout();
      return handler.next(err);
    }

    // 403 Forbidden — Let the UI layer handle (permission denied screen, etc.)
    if (status == 403) {
      return handler.next(err);
    }

    // 404 on the active user's own endpoint — stale account, force logout
    if (status == 404 && req.path.contains(_userRoot)) {
      final activeUserId = AuthStorage.activeUserId;
      if (activeUserId != null && req.path.contains(activeUserId)) {
        AppLogger.error('🔑 Active user not found (404). Force logging out.');
        await _forceLogout();
      }
    }

    return handler.next(err);
  }

  /* =========================================================
     FORCE LOGOUT (guarded against re-entrancy)
  ========================================================= */

  Future<void> _forceLogout() async {
    final hasRemaining = await SessionService.revokeSession();
    AppSnackBar.showError(
      "Session expired or unauthorized. Please log in again.",
    );
    if (hasRemaining) {
      Get.offAllNamed(AppRoutes.common.dashboard);
    } else {
      Get.offAllNamed(AppRoutes.auth.login);
    }
  }
}
