import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_purpose.dart';
import 'package:vedx_frontend/core/files/domain/repositories/i_file_api_repository.dart';
import 'package:vedx_frontend/core/files/domain/services/i_file_transfer_service.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/user/data/enums/gender.dart';
import 'package:vedx_frontend/features/user/data/enums/user_status.dart';
import 'package:vedx_frontend/features/user/data/models/user_education_model.dart';
import 'package:vedx_frontend/features/user/data/models/user_full_model.dart';
import 'package:vedx_frontend/features/user/data/models/user_public_model.dart';
import 'package:vedx_frontend/features/user/domain/repositories/i_user_repository.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/utils/file_utils.dart';

class UserDetailsController extends GetxController {
  final IUserRepository _repository;

  UserDetailsController(this._repository);

  final RxBool isLoading = true.obs;
  final RxInt selectedTabIndex = 0.obs;
  UserPublicModel? publicProfile;
  UserFullModel? fullProfile;

  late String userId;

  bool get isCurrentUser =>
      userId == AuthStorage.activeUserId || userId.isEmpty;

  @override
  void onInit() {
    super.onInit();
    userId = Get.parameters['id'] ?? Get.arguments?['userId'] ?? '';
    if (userId.isEmpty) {
      userId = AuthStorage.activeUserId ?? '';
    }
    if (userId.isNotEmpty) {
      loadUserDetails(userId);
    } else {
      isLoading.value = false;
      AppSnackBar.showError('User ID is required');
    }
  }

  Future<void> loadUserDetails(String un) async {
    isLoading.value = true;
    try {
      final user = await _repository.getById(un);
      if (user != null) {
        if (user.email != null || user.phone != null) {
          fullProfile = user;
        } else {
          publicProfile = UserPublicModel(
            id: user.id,
            name: user.name,
            username: user.username,
            avatarUrl: user.avatarUrl,
            bio: user.bio,
            isVerified: user.isVerified,
            isPrivate: user.isPrivate,
            gender: user.gender,
            status: user.status,
            createdAt: user.createdAt,
          );
        }
      } else {
        AppSnackBar.showError('User not found');
      }
    } catch (e) {
      AppSnackBar.showError('Failed to load profile');
    } finally {
      isLoading.value = false;
    }
  }

  bool get isFullProfile => fullProfile != null;

  String get name => fullProfile?.name ?? publicProfile?.name ?? '';
  String get userHandle =>
      fullProfile?.username ?? publicProfile?.username ?? '';
  String? get avatar => fullProfile?.avatarUrl ?? publicProfile?.avatarUrl;
  String get bio => fullProfile?.bio ?? publicProfile?.bio ?? '';
  bool get isVerified =>
      fullProfile?.isVerified ?? publicProfile?.isVerified ?? false;
  bool get isPrivate =>
      fullProfile?.isPrivate ?? publicProfile?.isPrivate ?? false;
  Gender? get gender => fullProfile?.gender ?? publicProfile?.gender;
  UserStatus? get status => fullProfile?.status ?? publicProfile?.status;

  Future<void> _handleAction(
    BuildContext context,
    Future<ApiResponse> Function() action,
    String successMessage, {
    required String title,
    String? content,
    IconData? icon,
    bool isDestructive = false,
    bool reload = true,
  }) async {
    final bool? confirmed;
    if (isDestructive) {
      confirmed = await AppDialog.showDestructiveConfirm(
        context: context,
        title: title,
        content: content,
        icon: icon ?? Icons.warning_amber_rounded,
      );
    } else {
      confirmed = await AppDialog.showConfirm(
        context: context,
        title: title,
        content: content,
        icon: icon,
      );
    }

    if (confirmed != true) return;

    try {
      final res = await action();
      if (res.success) {
        AppSnackBar.showSuccess(successMessage);
        if (reload) await loadUserDetails(userId);
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError('Operation failed');
    }
  }

  Future<void> suspend(
    BuildContext context,
    String reason,
    String duration,
  ) async {
    await _handleAction(
      context,
      () => _repository.suspend(userId, reason, duration),
      'User suspended successfully',
      title: 'Suspend User',
      content: 'Are you sure you want to suspend this user?',
      icon: Icons.pause_circle_outline,
    );
  }

  Future<void> activate(BuildContext context) async {
    await _handleAction(
      context,
      () => _repository.activate(userId),
      'User activated successfully',
      title: 'Activate User',
      content: 'Are you sure you want to activate this user?',
      icon: Icons.play_circle_outline,
    );
  }

  Future<void> block(BuildContext context, String reason) async {
    await _handleAction(
      context,
      () => _repository.block(userId, reason),
      'User blocked successfully',
      title: 'Block User',
      content: 'Are you sure you want to block this user?',
      isDestructive: true,
      icon: Icons.block,
    );
  }

  Future<void> unblock(BuildContext context) async {
    await _handleAction(
      context,
      () => _repository.unblock(userId),
      'User unblocked successfully',
      title: 'Unblock User',
      content: 'Are you sure you want to unblock this user?',
      icon: Icons.lock_open,
    );
  }

  Future<void> deleteUser(BuildContext context) async {
    await _handleAction(
      context,
      () => _repository.deleteUser(userId),
      'User deleted successfully',
      title: 'Delete User',
      content:
          'Are you sure you want to delete this user? This is a soft-delete.',
      isDestructive: true,
      icon: Icons.delete_outline,
    );
  }

  Future<void> restore(BuildContext context) async {
    await _handleAction(
      context,
      () => _repository.restore(userId),
      'User restored successfully',
      title: 'Restore User',
      content: 'Are you sure you want to restore this user?',
      icon: Icons.restore,
    );
  }

  DateTime? get createdAt => fullProfile?.createdAt ?? publicProfile?.createdAt;

  List<UserEducationModel>? get education =>
      fullProfile?.education ?? publicProfile?.education;
  List<String>? get skills => fullProfile?.skills ?? publicProfile?.skills;
  String? get aadhaar => fullProfile?.aadhaar;

  final RxBool isAvatarUploading = false.obs;

  Future<void> pickAndUploadAvatar() async {
    try {
      final file = await FileUtils.pickFile(
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      );
      if (file == null) return;

      isAvatarUploading.value = true;

      final String mimeType = await FileUtils.getMimeType(file);
      final intent = await Get.find<IFileApiRepository>().createUploadSession(
        purpose: FilePurpose.userAvatar,
        sizeBytes: await file.length(),
        declaredMimeType: mimeType,
        originalName: path.basename(file.path),
      );

      final success = await Get.find<IFileTransferService>().uploadToSignedUrl(
        file: file,
        uploadUrl: intent.uploadUrl,
        method: intent.method,
        headers: intent.headers,
        mimeType: mimeType,
      );

      if (!success) {
        throw Exception("Failed to upload avatar to storage.");
      }

      final uploadedModel = await Get.find<IFileApiRepository>().completeUploadSession(
        intent.fileId,
      );

      final res = await _repository.update(userId, {
        'avatarId': uploadedModel.id,
      });
      if (res.success) {
        AppSnackBar.showSuccess("Profile picture updated");
        await loadUserDetails(userId);
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to upload profile picture: $e");
    } finally {
      isAvatarUploading.value = false;
    }
  }

  Future<void> removeAvatar() async {
    try {
      isAvatarUploading.value = true;
      final res = await _repository.update(userId, {'avatarId': null});
      if (res.success) {
        AppSnackBar.showSuccess("Profile picture removed");
        await loadUserDetails(userId);
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to remove profile picture: $e");
    } finally {
      isAvatarUploading.value = false;
    }
  }
}
