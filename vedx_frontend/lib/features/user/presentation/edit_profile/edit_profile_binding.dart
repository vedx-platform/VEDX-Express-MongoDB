import 'package:get/get.dart';
import 'package:vedx_frontend/features/user/domain/repositories/i_user_repository.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/edit_profile_controller.dart';

class EditProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EditProfileController>(
      () => EditProfileController(Get.find<IUserRepository>()),
    );
  }
}
