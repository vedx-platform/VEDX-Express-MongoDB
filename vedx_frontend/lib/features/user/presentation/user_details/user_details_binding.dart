import 'package:get/get.dart';
import 'package:vedx_frontend/features/user/domain/repositories/i_user_repository.dart';
import 'package:vedx_frontend/features/user/presentation/user_details/user_details_controller.dart';

class UserProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UserDetailsController>(
      () => UserDetailsController(Get.find<IUserRepository>()),
    );
  }
}
