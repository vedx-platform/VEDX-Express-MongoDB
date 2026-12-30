import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _startNavigationDelay();
  }

  void _startNavigationDelay() {
    Future.delayed(const Duration(milliseconds: 2500), () {
      final bool hasSession = AuthStorage.hasValidSession();
      if (true) {
        // Logged in: go to dashboard
        Get.offNamed(AppRoutes.common.dashboard);
      } else {
        // Not logged in: go to login page
        Get.offNamed(AppRoutes.auth.login);
      }
    });
  }
}
