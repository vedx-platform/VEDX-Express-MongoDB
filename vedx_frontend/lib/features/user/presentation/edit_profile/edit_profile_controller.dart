import 'package:get/get.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/user/data/models/user_form_mapper.dart';
import 'package:vedx_frontend/features/user/data/models/user_full_model.dart';
import 'package:vedx_frontend/features/user/domain/repositories/i_user_repository.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

class EditProfileController extends GetxController {
  final IUserRepository _repository;

  EditProfileController(this._repository);

  final RxBool isLoading = true.obs;
  final RxBool isSubmitting = false.obs;
  final Rxn<UserFullModel> user = Rxn<UserFullModel>();
  late final String userId;

  @override
  void onInit() {
    super.onInit();
    userId =
        Get.parameters['id'] ??
        Get.arguments?['userId'] ??
        AuthStorage.activeUserId ??
        '';
    loadUserProfile();
  }

  Future<void> loadUserProfile() async {
    if (userId.isEmpty) {
      isLoading.value = false;
      AppSnackBar.showError("User ID is required");
      return;
    }

    isLoading.value = true;
    try {
      final data = await _repository.getById(userId);
      if (data != null) {
        user.value = data;
      } else {
        AppSnackBar.showError("User not found");
      }
    } catch (e) {
      AppSnackBar.showError("Failed to load user profile: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<ApiResponse> submitSection(Map<String, dynamic> payload) async {
    isSubmitting.value = true;
    try {
      final response = await _repository.update(userId, payload);
      if (response.success) {
        AppSnackBar.showSuccess(
          response.message.isNotEmpty
              ? response.message
              : "Section updated successfully",
        );
        await loadUserProfile();
      } else {
        AppSnackBar.showError(response.message);
      }
      return response;
    } catch (e) {
      final err = ApiResponse.error(message: e.toString(), statusCode: 500);
      AppSnackBar.showError("Failed to update section: $e");
      return err;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<ApiResponse> submit(Map<String, dynamic> formValues) async {
    try {
      final payload = UserFormMapper.toApiJson(formValues);
      return await submitSection(payload);
    } catch (e) {
      return ApiResponse.error(message: e.toString(), statusCode: 500);
    }
  }
}
