import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/auth/data/enums/otp_purpose_enum.dart';
import 'package:vedx_frontend/features/auth/data/requests/reset_password_request.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/utils/app_masks.dart';

enum ForgotStep { phone, verifyOtp, reset }

class ForgotPasswordController extends GetxController {
  final IAuthRepository _repository;

  ForgotPasswordController(this._repository);

  final step = ForgotStep.phone.obs;

  final phoneController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isLoading = false.obs;
  final RxInt resendDurationSeconds = 60.obs;

  String? challengeToken;
  String? phone;

  // ------------------ SEND OTP FOR FORGOT PASSWORD ------------------
  Future<void> sendOtp() async {
    final inputPhone = AppMasks.cleanPhone(phoneController.text);

    if (inputPhone.isEmpty || inputPhone.length != 10) {
      AppSnackBar.showError('Please enter a valid 10-digit phone number');
      return;
    }

    try {
      isLoading.value = true;

      final response = await _repository.sendOtp(inputPhone, OtpPurpose.forgotPassword);

      if (!response.success) {
        AppSnackBar.showError(response.message);
        return;
      }

      phone = inputPhone;

      final responseData = response.data is Map
          ? Map<String, dynamic>.from(response.data)
          : {};
      final resendDuration =
          (responseData['resendDurationSeconds'] as num?)?.toInt() ?? 60;

      resendDurationSeconds.value = resendDuration;
      step.value = ForgotStep.verifyOtp;
    } catch (e) {
      AppSnackBar.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------ VERIFY OTP & GET CHALLENGE TOKEN ------------------
  Future<void> verifyOtp(String otp) async {
    if (phone == null) {
      AppSnackBar.showError('Phone number missing');
      return;
    }

    try {
      isLoading.value = true;

      final response = await _repository.verifyOtp(
        phone!,
        OtpPurpose.forgotPassword,
        otp,
      );

      if (!response.success) {
        AppSnackBar.showError(response.message);
        return;
      }

      challengeToken = response.data?['challengeToken']?.toString();
      if (challengeToken == null || challengeToken!.isEmpty) {
        AppSnackBar.showError('Invalid challenge token received');
        return;
      }

      step.value = ForgotStep.reset;
    } catch (e) {
      AppSnackBar.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------ RESET PASSWORD ------------------
  Future<void> resetPassword() async {
    final pass = newPasswordController.text.trim();
    final confirm = confirmPasswordController.text.trim();

    if (pass.isEmpty || confirm.isEmpty) {
      AppSnackBar.showError("Please fill all fields");
      return;
    }

    if (pass.length < 8) {
      AppSnackBar.showError("Password must be at least 8 characters");
      return;
    }

    if (pass.length > 64) {
      AppSnackBar.showError("Password cannot exceed 64 characters");
      return;
    }

    if (pass != confirm) {
      AppSnackBar.showError("Passwords do not match");
      return;
    }

    if (challengeToken == null) {
      AppSnackBar.showError("Challenge token missing");
      return;
    }

    try {
      isLoading.value = true;

      final res = await _repository.resetPassword(
        ResetPasswordRequest(
          challengeToken: challengeToken!,
          newPassword: pass,
        ),
      );

      if (!res.success) {
        AppSnackBar.showError(res.message);
        return;
      }

      AppSnackBar.showSuccess("Password reset successfully");

      Get.offAllNamed(AppRoutes.auth.login);
    } catch (e) {
      AppSnackBar.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    phoneController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
