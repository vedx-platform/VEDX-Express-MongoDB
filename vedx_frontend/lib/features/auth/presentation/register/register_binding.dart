import 'package:get/get.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/features/auth/presentation/register/register_controller.dart';

class UserRegistrationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UserRegistrationController>(
      () => UserRegistrationController(Get.find<IAuthRepository>()),
    );
  }
}
