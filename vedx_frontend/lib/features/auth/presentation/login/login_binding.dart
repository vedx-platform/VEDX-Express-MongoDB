import 'package:get/get.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/features/auth/presentation/login/login_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(
      () => LoginController(Get.find<IAuthRepository>()),
    );
  }
}
