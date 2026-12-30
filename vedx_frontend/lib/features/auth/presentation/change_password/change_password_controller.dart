import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/features/auth/data/requests/change_password_request.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/utils/navigation_utils.dart';

class ChangePasswordController extends GetxController {
  final IAuthRepository _repository;

  ChangePasswordController(this._repository);

  final oldPassword = TextEditingController();
  final newPassword = TextEditingController();
  final reEnterPassword = TextEditingController();

  final isLoading = false.obs;

  Future<void> changePassword() async {
    final oldPass = oldPassword.text.trim();
    final newPass = newPassword.text.trim();
    final confirm = reEnterPassword.text.trim();

    if (oldPass.isEmpty || newPass.isEmpty || confirm.isEmpty) {
      AppSnackBar.showError("Please fill all fields");
      return;
    }

    if (newPass.length < 8) {
      AppSnackBar.showError("New password must be at least 8 characters");
      return;
    }

    if (newPass.length > 64) {
      AppSnackBar.showError("New password cannot exceed 64 characters");
      return;
    }

    if (oldPass.length < 8) {
      AppSnackBar.showError("Old password must be at least 8 characters");
      return;
    }

    if (oldPass.length > 64) {
      AppSnackBar.showError("Old password cannot exceed 64 characters");
      return;
    }

    if (newPass != confirm) {
      AppSnackBar.showError("Passwords do not match");
      return;
    }

    try {
      isLoading.value = true;

      final res = await _repository.changePassword(
        ChangePasswordRequest(oldPassword: oldPass, newPassword: newPass),
      );

      if (!res.success) {
        AppSnackBar.showError(res.message);
        return;
      }

      AppSnackBar.showSuccess("Password changed successfully");
      NavigationUtils.pop(NavigationUtils.globalContext!);
    } catch (e) {
      AppSnackBar.showError(e.toString().replaceAll("Exception:", "").trim());
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    oldPassword.dispose();
    newPassword.dispose();
    reEnterPassword.dispose();
    super.onClose();
  }
}
