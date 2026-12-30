import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/auth/data/enums/otp_purpose_enum.dart';
import 'package:vedx_frontend/features/auth/data/requests/get_login_accounts_request.dart';
import 'package:vedx_frontend/features/auth/data/requests/login_with_password_request.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/features/user/data/models/user_mini_model.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

enum LoginStep { phone, verifyOtp, accountSelect, password }

class LoginController extends GetxController {
  final IAuthRepository _repository;

  LoginController(this._repository);

  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  final step = LoginStep.phone.obs;

  final RxString phoneNumber = ''.obs;
  final RxString challengeToken = ''.obs;
  final RxInt resendDurationSeconds = 60.obs;
  final RxString maskedPhoneNumber = ''.obs;

  static const int maxAuthAttempts = 3;
  final RxInt otpAttempts = 0.obs;
  final RxInt passwordAttempts = 0.obs;

  final RxList<UserMiniModel> accounts = <UserMiniModel>[].obs;
  final Rxn<UserMiniModel> selectedAccount = Rxn<UserMiniModel>();

  final RxBool isLoading = false.obs;
  final RxBool isPhoneValid = false.obs;
  final RxBool isPasswordValid = false.obs;
  final RxBool isPasswordHidden = true.obs;

  @override
  void onInit() {
    super.onInit();

    phoneController.addListener(() {
      final clean = phoneController.text.replaceAll(' ', '').trim();
      isPhoneValid.value = clean.length == 10;
    });

    passwordController.addListener(() {
      isPasswordValid.value = passwordController.text.trim().length >= 8;
    });
  }

  @override
  void onClose() {
    phoneController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  // ------------------ STEP 1: SEND LOGIN OTP ------------------
  Future<void> verifyPhone() async {
    final phone = phoneController.text.replaceAll(' ', '').trim();
    if (phone.length != 10) {
      AppSnackBar.showError("Invalid phone number");
      return;
    }

    try {
      isLoading.value = true;
      otpAttempts.value = 0;
      passwordAttempts.value = 0;

      final response = await _repository.sendOtp(phone, OtpPurpose.login);

      if (!response.success) {
        AppSnackBar.showError(response.message);
        return;
      }

      phoneNumber.value = phone;

      final responseData = response.data is Map
          ? Map<String, dynamic>.from(response.data)
          : {};
      final maskedPhone = responseData['phone']?.toString() ?? phone;
      final resendDuration =
          (responseData['resendDurationSeconds'] as num?)?.toInt() ?? 60;

      maskedPhoneNumber.value = maskedPhone;
      resendDurationSeconds.value = resendDuration;
      step.value = LoginStep.verifyOtp;
    } catch (e) {
      AppSnackBar.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------ STEP 2: VERIFY OTP & GET ACCOUNTS ------------------
  Future<void> verifyRegistration(String otp) async {
    try {
      isLoading.value = true;

      // 1. Verify OTP with generic OTP API
      final response = await _repository.verifyOtp(
        phoneNumber.value,
        OtpPurpose.login,
        otp,
      );

      if (!response.success) {
        final message = response.message;
        final isExpired =
            message.toLowerCase().contains("expired") ||
            message.toLowerCase().contains("too many") ||
            message.toLowerCase().contains("invalid attempts");

        if (isExpired) {
          AppSnackBar.showError(message);
          step.value = LoginStep.phone;
          otpAttempts.value = 0;
          return;
        }

        otpAttempts.value++;
        if (otpAttempts.value >= maxAuthAttempts) {
          AppSnackBar.showError(
            "Maximum OTP attempts reached ($maxAuthAttempts). Please restart login.",
          );
          step.value = LoginStep.phone;
          otpAttempts.value = 0;
          return;
        }

        AppSnackBar.showError(
          "$message (Attempt ${otpAttempts.value} of $maxAuthAttempts)",
        );
        return;
      }

      otpAttempts.value = 0;
      final token = response.data?["challengeToken"]?.toString() ?? "";
      challengeToken.value = token;

      // 2. Fetch eligible accounts using challenge token
      final accountsResponse = await _repository.getLoginAccounts(
        GetLoginAccountsRequest(challengeToken: token),
      );

      if (!accountsResponse.success) {
        AppSnackBar.showError(accountsResponse.message);
        step.value = LoginStep.phone;
        return;
      }

      final List rawAccounts = accountsResponse.data?["accounts"] ?? [];
      accounts.value = rawAccounts
          .map((json) => UserMiniModel.fromJson(json))
          .toList();

      if (accounts.length == 1) {
        selectedAccount.value = accounts.first;
        step.value = LoginStep.password;
      } else {
        step.value = LoginStep.accountSelect;
      }
    } catch (e) {
      AppSnackBar.showError(e.toString());
      step.value = LoginStep.phone;
      otpAttempts.value = 0;
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------ STEP 3: SELECT ACCOUNT ------------------
  void selectAccount(UserMiniModel acc) {
    selectedAccount.value = acc;
    step.value = LoginStep.password;
  }

  // ------------------ STEP 4: LOGIN WITH PASSWORD ------------------
  Future<void> login() async {
    final pass = passwordController.text.trim();
    if (pass.isEmpty) {
      AppSnackBar.showError("Enter password");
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

    try {
      isLoading.value = true;

      final response = await _repository.loginWithPassword(
        LoginWithPasswordRequest(
          identifier: selectedAccount.value?.username ?? phoneNumber.value,
          password: pass,
          challengeToken: challengeToken.value,
        ),
      );

      if (!response.success) {
        final message = response.message;
        final isExpired =
            message.toLowerCase().contains("expired") ||
            message.toLowerCase().contains("session") ||
            message.toLowerCase().contains("token");

        if (isExpired) {
          AppSnackBar.showError(message);
          step.value = LoginStep.phone;
          passwordAttempts.value = 0;
          return;
        }

        passwordAttempts.value++;
        if (passwordAttempts.value >= maxAuthAttempts) {
          AppSnackBar.showError(
            "Maximum login attempts reached ($maxAuthAttempts). Please restart login.",
          );
          step.value = LoginStep.phone;
          passwordController.clear();
          passwordAttempts.value = 0;
          return;
        }

        AppSnackBar.showError(
          "$message (Attempt ${passwordAttempts.value} of $maxAuthAttempts)",
        );
        return;
      }

      passwordAttempts.value = 0;
      AppSnackBar.showSuccess("Login successful!");
      Get.offAllNamed(AppRoutes.common.dashboard);
    } catch (e) {
      AppSnackBar.showError("Login failed");
      step.value = LoginStep.phone;
      passwordAttempts.value = 0;
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------ RESEND OTP ------------------
  Future<void> resendRegistrationOTP() async {
    try {
      otpAttempts.value = 0;
      final res = await _repository.resendOtp(phoneNumber.value, OtpPurpose.login);

      if (!res.success) {
        AppSnackBar.showError(res.message);
        step.value = LoginStep.phone;
        return;
      }

      AppSnackBar.showSuccess("OTP resent");
    } catch (e) {
      AppSnackBar.showError(e.toString());
      step.value = LoginStep.phone;
    }
  }
}
