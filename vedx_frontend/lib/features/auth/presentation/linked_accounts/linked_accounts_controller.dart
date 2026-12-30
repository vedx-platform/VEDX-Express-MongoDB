import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/core/socket/socket_service.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/core/storage/cache_storage.dart';
import 'package:vedx_frontend/core/storage/models/local_account.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/features/user/data/models/user_full_model.dart';
import 'package:vedx_frontend/features/user/data/models/user_mini_model.dart';
import 'package:vedx_frontend/features/user/domain/repositories/i_user_repository.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

class LinkedAccountsController extends GetxController {
  final IAuthRepository _authRepo;
  final IUserRepository _userRepo;

  LinkedAccountsController(this._authRepo, this._userRepo);

  final RxList<LocalAccount> accounts = <LocalAccount>[].obs;
  final RxMap<String, UserMiniModel> accountUsers =
      <String, UserMiniModel>{}.obs;

  final RxBool updating = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadAccounts();
  }

  void loadAccounts() {
    final list = AuthStorage.accounts.values.toList();

    list.sort((a, b) {
      if (a.lastUsed == null) return 1;
      if (b.lastUsed == null) return -1;
      return b.lastUsed!.compareTo(a.lastUsed!);
    });
    accounts.value = list;

    fetchAccountUsers();
  }

  Future<void> fetchAccountUsers() async {
    final ids = accounts.map((acc) => acc.userId).toList();

    if (ids.isEmpty) {
      accountUsers.clear();
      return;
    }

    try {
      final Map<String, UserMiniModel> usersById = <String, UserMiniModel>{};

      if (ids.length == 1) {
        final user = await _userRepo.getMiniById(ids.first);
        if (user != null) {
          usersById[user.id] = user;
        }
      } else {
        final result = await _userRepo.getMiniByIds(ids);
        for (final user in result.values) {
          usersById[user.id] = user;
        }
      }

      accountUsers.assignAll(usersById);
    } catch (e) {
      // Ignored: failure to fetch mini user profiles does not block account switching
    }
  }

  void addAccount() {
    Get.toNamed(AppRoutes.auth.login);
  }

  Future<void> switchAccountUser(String userId) async {
    try {
      if (userId == AuthStorage.activeUserId) return;

      updating.value = true;

      await AuthStorage.setActiveAccount(userId);

      final res = await _authRepo.getMe(forceRefresh: true);

      if (!res.success) {
        if (res.statusCode == 401 || res.statusCode == 403) {
          await AuthStorage.removeAccount(userId);
          AppSnackBar.showError("Session expired for this account.");
          loadAccounts();
        } else {
          AppSnackBar.showError("Connection error: Could not verify account.");
        }
        return;
      }

      await CacheStorage.clear();
      SocketService.instance.reconnect();

      final profile = res.data;
      if (profile != null) {
        final activeUser = UserFullModel.fromJson(profile);
        AppSnackBar.showSuccess("Switched to ${activeUser.name}");
      }

      Get.offAllNamed(AppRoutes.common.dashboard);
    } catch (e) {
      AppSnackBar.showError("Failed to switch account: $e");
    } finally {
      updating.value = false;
    }
  }

  Future<void> removeAccount(String userId) async {
    try {
      final isActive = userId == AuthStorage.activeUserId;

      await AuthStorage.removeAccount(userId);
      loadAccounts();

      if (isActive) {
        if (accounts.isNotEmpty) {
          await switchAccountUser(accounts.first.userId);
        } else {
          Get.offAllNamed(AppRoutes.auth.login);
        }
      }

      AppSnackBar.showSuccess("Account removed from this device");
    } catch (e) {
      AppSnackBar.showError("Failed to remove account: $e");
    }
  }

  Future<void> logout() async {
    try {
      await _authRepo.logoutAll();

      final remaining = AuthStorage.accounts.values
          .where((u) => u.userId != AuthStorage.activeUserId)
          .toList();

      if (remaining.isNotEmpty) {
        await switchAccountUser(remaining.first.userId);
      } else {
        Get.offAllNamed(AppRoutes.auth.login);
      }
    } catch (_) {
      AppSnackBar.showError("Logout failed");
    }
  }
}
