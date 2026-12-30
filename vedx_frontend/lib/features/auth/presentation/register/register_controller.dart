import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/features/auth/data/enums/otp_purpose_enum.dart';
import 'package:vedx_frontend/features/auth/data/requests/complete_registration_request.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/features/user/data/enums/gender.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/utils/app_masks.dart';

enum RegisterFormStep { personalInfo, contactInfo, passwordSetup, success }

class UserRegistrationController extends GetxController {
  final IAuthRepository _repository;

  UserRegistrationController(this._repository);

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final aadhaarController = TextEditingController();
  final reAadhaarController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  final Rx<Gender?> selectedGender = Rx<Gender?>(null);

  final RxString phoneNumber = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool isPasswordHidden = true.obs;
  final RxBool isConfirmPasswordHidden = true.obs;

  final RxBool showOtpVerification = false.obs;
  final RxInt resendDurationSeconds = 60.obs;
  final RxString maskedPhone = ''.obs;

  static const int maxAuthAttempts = 3;
  final RxInt otpAttempts = 0.obs;

  final step = RegisterFormStep.personalInfo.obs;

  // Password strength variables
  final RxDouble passwordStrength = 0.0.obs;
  final RxString passwordStrengthLabel = ''.obs;
  final Rx<Color> passwordStrengthColor = Rx<Color>(Colors.transparent);

  @override
  void onInit() {
    super.onInit();
    passwordController.addListener(_onPasswordChanged);
  }

  @override
  void onClose() {
    passwordController.removeListener(_onPasswordChanged);
    nameController.dispose();
    phoneController.dispose();
    aadhaarController.dispose();
    reAadhaarController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  void _onPasswordChanged() {
    final value = passwordController.text;
    if (value.isEmpty) {
      passwordStrength.value = 0.0;
      passwordStrengthLabel.value = '';
      passwordStrengthColor.value = Colors.transparent;
      return;
    }

    double score = 0.0;
    if (value.length >= 8) score += 0.4;
    if (RegExp(r'[0-9]').hasMatch(value)) score += 0.2;
    if (RegExp(r'[a-zA-Z]').hasMatch(value)) score += 0.2;
    if (RegExp(r'[!@#\$&*~_]').hasMatch(value)) score += 0.2;

    passwordStrength.value = score;
    if (score < 0.4) {
      passwordStrengthLabel.value = 'Too Short';
      passwordStrengthColor.value = Colors.red;
    } else if (score < 0.8) {
      passwordStrengthLabel.value = 'Medium';
      passwordStrengthColor.value = Colors.orange;
    } else {
      passwordStrengthLabel.value = 'Strong';
      passwordStrengthColor.value = Colors.green;
    }
  }

  bool validatePersonalInfo() {
    if (nameController.text.trim().isEmpty) {
      AppSnackBar.showError("Name is required");
      return false;
    }
    if (selectedDate.value == null) {
      AppSnackBar.showError("Date of birth is required");
      return false;
    }
    if (selectedGender.value == null) {
      AppSnackBar.showError("Gender is required");
      return false;
    }
    return true;
  }

  bool validateContactInfo() {
    final aadhaar = AppMasks.cleanAadhaar(aadhaarController.text);
    final reAadhaar = AppMasks.cleanAadhaar(reAadhaarController.text);
    final phone = AppMasks.cleanPhone(phoneController.text);

    if (aadhaar.length != 12 || int.tryParse(aadhaar) == null) {
      AppSnackBar.showError("Aadhaar must be a 12-digit number");
      return false;
    }
    if (aadhaar != reAadhaar) {
      AppSnackBar.showError("Aadhaar numbers do not match");
      return false;
    }
    final regExp = RegExp(r'^[6-9]\d{9}$');
    if (!regExp.hasMatch(phone)) {
      AppSnackBar.showError(
        "Please enter a valid 10-digit Indian phone number",
      );
      return false;
    }
    return true;
  }

  bool validatePasswordSetup() {
    final pass = passwordController.text;
    final confirm = confirmPasswordController.text;

    if (pass.length < 8) {
      AppSnackBar.showError("Password must be at least 8 characters");
      return false;
    }
    if (pass.length > 64) {
      AppSnackBar.showError("Password cannot exceed 64 characters");
      return false;
    }
    if (pass != confirm) {
      AppSnackBar.showError("Passwords do not match");
      return false;
    }
    return true;
  }

  // Initiate Registration: Sends OTP via generic OTP service for REGISTER purpose
  Future<void> initiateRegistration() async {
    if (!validatePersonalInfo() ||
        !validateContactInfo() ||
        !validatePasswordSetup()) {
      return;
    }

    try {
      isLoading.value = true;
      otpAttempts.value = 0;

      final cleanPhone = AppMasks.cleanPhone(phoneController.text);

      final response = await _repository.sendOtp(cleanPhone, OtpPurpose.register);

      if (!response.success) {
        AppSnackBar.showError(response.message);
        return;
      }

      phoneNumber.value = cleanPhone;

      final responseData = response.data is Map
          ? Map<String, dynamic>.from(response.data)
          : {};
      maskedPhone.value =
          responseData['phone']?.toString() ?? phoneNumber.value;
      resendDurationSeconds.value =
          (responseData['resendDurationSeconds'] as num?)?.toInt() ?? 60;

      showOtpVerification.value = true;
    } catch (e) {
      AppSnackBar.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // Verify OTP & Complete Registration with REGISTER challenge token
  Future<void> verifyOtpAndRegister(String otp) async {
    try {
      isLoading.value = true;

      // 1. Verify OTP with generic OTP API
      final verifyResponse = await _repository.verifyOtp(
        phoneNumber.value,
        OtpPurpose.register,
        otp,
      );

      if (!verifyResponse.success) {
        final message = verifyResponse.message;
        final isExpired =
            message.toLowerCase().contains("expired") ||
            message.toLowerCase().contains("too many") ||
            message.toLowerCase().contains("invalid attempts");

        if (isExpired) {
          AppSnackBar.showError(message);
          showOtpVerification.value = false;
          step.value = RegisterFormStep.personalInfo;
          otpAttempts.value = 0;
          return;
        }

        otpAttempts.value++;
        if (otpAttempts.value >= maxAuthAttempts) {
          AppSnackBar.showError(
            "Maximum OTP attempts reached ($maxAuthAttempts). Please restart registration.",
          );
          showOtpVerification.value = false;
          step.value = RegisterFormStep.personalInfo;
          otpAttempts.value = 0;
          return;
        }

        AppSnackBar.showError(
          "$message (Attempt ${otpAttempts.value} of $maxAuthAttempts)",
        );
        return;
      }

      otpAttempts.value = 0;
      final challengeToken =
          verifyResponse.data?["challengeToken"]?.toString() ?? "";

      // 2. Complete Registration using REGISTER challenge token
      final cleanAadhaar = AppMasks.cleanAadhaar(aadhaarController.text);
      final completeResponse = await _repository.completeRegistration(
        CompleteRegistrationRequest(
          challengeToken: challengeToken,
          aadhaar: cleanAadhaar,
          name: nameController.text.trim(),
          password: passwordController.text,
          gender: selectedGender.value!,
          dob: selectedDate.value!,
        ),
      );

      if (!completeResponse.success) {
        AppSnackBar.showError(completeResponse.message);
        showOtpVerification.value = false;
        step.value = RegisterFormStep.personalInfo;
        return;
      }

      AppSnackBar.showSuccess("Registration successful");
      showOtpVerification.value = false;
      step.value = RegisterFormStep.success;
    } catch (e) {
      AppSnackBar.showError(e.toString());
      showOtpVerification.value = false;
      step.value = RegisterFormStep.personalInfo;
      otpAttempts.value = 0;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendRegistrationOTP() async {
    try {
      otpAttempts.value = 0;
      final res = await _repository.resendOtp(phoneNumber.value, OtpPurpose.register);
      if (!res.success) {
        AppSnackBar.showError(res.message);
        showOtpVerification.value = false;
        step.value = RegisterFormStep.personalInfo;
        return;
      }

      AppSnackBar.showSuccess("OTP resent");
    } catch (e) {
      AppSnackBar.showError(e.toString());
      showOtpVerification.value = false;
      step.value = RegisterFormStep.personalInfo;
    }
  }
}
