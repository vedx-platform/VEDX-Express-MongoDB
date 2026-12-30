import 'package:get/get.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/auth/data/enums/otp_purpose_enum.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/features/user/data/models/user_full_model.dart';
import 'package:vedx_frontend/features/user/domain/repositories/i_user_repository.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

class SettingsController extends GetxController {
  final IAuthRepository _authRepo;
  final IUserRepository _userRepo;

  SettingsController(this._authRepo, this._userRepo);

  /// 🔹 State
  final Rxn<UserFullModel> user = Rxn<UserFullModel>();
  final RxBool loadingUser = false.obs;
  final RxBool updating = false.obs;
  final RxString maskedPhone = ''.obs;
  final RxInt resendDurationSeconds = 30.obs;

  @override
  void onInit() {
    super.onInit();
    loadUser();
  }

  /// 🔹 Load user details from backend
  Future<void> loadUser() async {
    try {
      loadingUser.value = true;
      final res = await _authRepo.getMe(forceRefresh: true);
      if (res.success && res.data != null) {
        user.value = UserFullModel.fromJson(res.data);
      }
    } catch (_) {
      AppSnackBar.showError("Failed to load user");
    } finally {
      loadingUser.value = false;
    }
  }

  /// 🔹 Update profile privacy
  Future<bool> updatePrivacy(Map<String, dynamic> data) async {
    try {
      final userId = user.value?.id ?? AuthStorage.activeUserId;
      if (userId == null) throw "User ID not found";

      updating.value = true;
      final res = await _userRepo.updatePrivacy(userId, data);

      if (!res.success) {
        AppSnackBar.showError(res.message);
        return false;
      }

      AppSnackBar.showSuccess("Profile updated");
      await loadUser();
      return true;
    } catch (e) {
      AppSnackBar.showError("Failed to update profile: $e");
      return false;
    } finally {
      updating.value = false;
    }
  }

  /// 🔹 Change username
  Future<bool> changeUsername(String newUsername) async {
    try {
      final userId = user.value?.id ?? AuthStorage.activeUserId;
      if (userId == null) throw "User ID not found";

      updating.value = true;
      final res = await _userRepo.update(userId, {'username': newUsername});

      if (!res.success) {
        AppSnackBar.showError(res.message);
        return false;
      }

      AppSnackBar.showSuccess("Username changed to @$newUsername");
      await loadUser();
      return true;
    } catch (e) {
      AppSnackBar.showError("Failed to change username: $e");
      return false;
    } finally {
      updating.value = false;
    }
  }

  /// 🔹 Request Change Email (Sends OTP via central OTP module)
  Future<bool> requestChangeEmail(String newEmail) async {
    try {
      final phone = user.value?.phone;
      if (phone == null || phone.isEmpty) throw "User phone number not found";

      updating.value = true;
      final res = await _authRepo.sendOtp(phone, OtpPurpose.changeEmail);

      if (!res.success) {
        AppSnackBar.showError(res.message);
        return false;
      }

      maskedPhone.value = phone;
      resendDurationSeconds.value = 60;

      AppSnackBar.showSuccess("OTP sent to your registered phone number");
      return true;
    } catch (e) {
      AppSnackBar.showError("Failed to request email change: $e");
      return false;
    } finally {
      updating.value = false;
    }
  }

  /// 🔹 Verify OTP & complete Email change using Challenge Token
  Future<bool> verifyChangeEmail(String newEmail, String otp) async {
    try {
      final userId = user.value?.id ?? AuthStorage.activeUserId;
      final phone = user.value?.phone;
      if (userId == null || phone == null) throw "User details not found";

      updating.value = true;

      // 1. Verify OTP with central OTP module to receive single-use challenge token
      final verifyRes = await _authRepo.verifyOtp(phone, OtpPurpose.changeEmail, otp);
      if (!verifyRes.success || verifyRes.data == null) {
        AppSnackBar.showError(verifyRes.message);
        return false;
      }

      final challengeToken = verifyRes.data['challengeToken']?.toString();
      if (challengeToken == null || challengeToken.isEmpty) {
        AppSnackBar.showError("Failed to obtain verification challenge token");
        return false;
      }

      // 2. Call refactored User module endpoint with challenge token
      final res = await _userRepo.changeEmail(userId, newEmail, challengeToken);
      if (!res.success) {
        AppSnackBar.showError(res.message);
        return false;
      }

      AppSnackBar.showSuccess("Email updated successfully");
      await loadUser();
      return true;
    } catch (e) {
      AppSnackBar.showError("Failed to verify OTP: $e");
      return false;
    } finally {
      updating.value = false;
    }
  }

  /// 🔹 Request Change Aadhaar (Sends OTP via central OTP module)
  Future<bool> requestChangeAadhaar(String newAadhaar) async {
    try {
      final phone = user.value?.phone;
      if (phone == null || phone.isEmpty) throw "User phone number not found";

      updating.value = true;
      final res = await _authRepo.sendOtp(phone, OtpPurpose.changeAadhaar);

      if (!res.success) {
        AppSnackBar.showError(res.message);
        return false;
      }

      maskedPhone.value = phone;
      resendDurationSeconds.value = 60;

      AppSnackBar.showSuccess("OTP sent to your registered phone number");
      return true;
    } catch (e) {
      AppSnackBar.showError("Failed to request Aadhaar change: $e");
      return false;
    } finally {
      updating.value = false;
    }
  }

  /// 🔹 Verify OTP & complete Aadhaar change using Challenge Token
  Future<bool> verifyChangeAadhaar(String newAadhaar, String otp) async {
    try {
      final userId = user.value?.id ?? AuthStorage.activeUserId;
      final phone = user.value?.phone;
      if (userId == null || phone == null) throw "User details not found";

      updating.value = true;

      final verifyRes = await _authRepo.verifyOtp(phone, OtpPurpose.changeAadhaar, otp);
      if (!verifyRes.success || verifyRes.data == null) {
        AppSnackBar.showError(verifyRes.message);
        return false;
      }

      final challengeToken = verifyRes.data['challengeToken']?.toString();
      if (challengeToken == null || challengeToken.isEmpty) {
        AppSnackBar.showError("Failed to obtain verification challenge token");
        return false;
      }

      final res = await _userRepo.changeAadhaar(userId, newAadhaar, challengeToken);
      if (!res.success) {
        AppSnackBar.showError(res.message);
        return false;
      }

      AppSnackBar.showSuccess("Aadhaar number updated successfully");
      await loadUser();
      return true;
    } catch (e) {
      AppSnackBar.showError("Failed to verify OTP: $e");
      return false;
    } finally {
      updating.value = false;
    }
  }

  /// 🔹 Step 1 of Phone Change: Send OTP to current phone via central OTP module
  Future<bool> requestChangePhoneCurrent() async {
    try {
      final currentPhone = user.value?.phone;
      if (currentPhone == null || currentPhone.isEmpty) throw "Current phone not found";

      updating.value = true;
      final res = await _authRepo.sendOtp(currentPhone, OtpPurpose.changePhone);

      if (!res.success) {
        AppSnackBar.showError(res.message);
        return false;
      }

      AppSnackBar.showSuccess("OTP sent to your current phone number");
      return true;
    } catch (e) {
      AppSnackBar.showError("Failed to send OTP: $e");
      return false;
    } finally {
      updating.value = false;
    }
  }

  /// 🔹 Step 2 of Phone Change: Verify current OTP & send OTP to new phone via central OTP module
  Future<bool> verifyChangePhoneCurrent(String currentOtp, String newPhone) async {
    try {
      final currentPhone = user.value?.phone;
      if (currentPhone == null || currentPhone.isEmpty) throw "Current phone not found";

      updating.value = true;

      // Verify current phone OTP
      final verifyRes = await _authRepo.verifyOtp(currentPhone, OtpPurpose.changePhone, currentOtp);
      if (!verifyRes.success) {
        AppSnackBar.showError(verifyRes.message);
        return false;
      }

      // Send OTP to new phone number
      final sendRes = await _authRepo.sendOtp(newPhone, OtpPurpose.changePhone);
      if (!sendRes.success) {
        AppSnackBar.showError(sendRes.message);
        return false;
      }

      maskedPhone.value = newPhone;
      resendDurationSeconds.value = 60;

      AppSnackBar.showSuccess("OTP sent to the new phone number: $newPhone");
      return true;
    } catch (e) {
      AppSnackBar.showError("Failed to verify current phone OTP: $e");
      return false;
    } finally {
      updating.value = false;
    }
  }

  /// 🔹 Step 3 of Phone Change: Verify OTP on new phone & complete phone update using Challenge Token
  Future<bool> verifyChangePhoneNew(String newPhone, String newOtp) async {
    try {
      final userId = user.value?.id ?? AuthStorage.activeUserId;
      if (userId == null) throw "User ID not found";

      updating.value = true;

      // Verify new phone OTP to receive challenge token bound to newPhone
      final verifyRes = await _authRepo.verifyOtp(newPhone, OtpPurpose.changePhone, newOtp);
      if (!verifyRes.success || verifyRes.data == null) {
        AppSnackBar.showError(verifyRes.message);
        return false;
      }

      final challengeToken = verifyRes.data['challengeToken']?.toString();
      if (challengeToken == null || challengeToken.isEmpty) {
        AppSnackBar.showError("Failed to obtain verification challenge token");
        return false;
      }

      final res = await _userRepo.changePhone(userId, newPhone, challengeToken);
      if (!res.success) {
        AppSnackBar.showError(res.message);
        return false;
      }

      AppSnackBar.showSuccess("Phone number updated successfully");
      await loadUser();
      return true;
    } catch (e) {
      AppSnackBar.showError("Failed to verify new phone OTP: $e");
      return false;
    } finally {
      updating.value = false;
    }
  }
}
