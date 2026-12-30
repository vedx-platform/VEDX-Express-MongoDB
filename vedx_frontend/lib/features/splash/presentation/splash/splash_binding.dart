import 'package:get/get.dart';
import 'package:vedx_frontend/features/splash/presentation/splash/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SplashController());
  }
}
