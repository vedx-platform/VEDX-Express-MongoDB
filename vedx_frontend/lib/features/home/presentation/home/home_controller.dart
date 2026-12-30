import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/features/membership/data/models/my_active_membership_model.dart';
import 'package:vedx_frontend/features/membership/domain/repositories/i_membership_repository.dart';
import 'package:vedx_frontend/features/user/data/models/user_full_model.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

class HomeController extends GetxController {
  final IMembershipRepository _membershipRepo;
  final IAuthRepository _authRepo;

  HomeController(this._membershipRepo, this._authRepo);

  final Rxn<UserFullModel> user = Rxn<UserFullModel>();
  final RxList<MyActiveMembershipModel> memberships =
      <MyActiveMembershipModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool switchingMembership = false.obs;

  /// 🔹 Switch active membership
  Future<void> switchMembership(
    BuildContext context,
    String membershipId,
  ) async {
    final currentId = AuthStorage.activeMembershipId;
    if (switchingMembership.value || membershipId == currentId) return;

    try {
      switchingMembership.value = true;
      final res = await _authRepo.switchMembership(membershipId);

      if (!res.success) {
        AppSnackBar.showError(res.message);
        return;
      }

      // Re-sort in-memory memberships with new active membership at top
      final items = List<MyActiveMembershipModel>.from(memberships);
      items.sort((a, b) {
        if (a.id == membershipId) return -1;
        if (b.id == membershipId) return 1;
        return 0;
      });
      memberships.assignAll(items);

      AppSnackBar.showSuccess("Membership switched");
      Get.back();
      Get.back();
    } catch (e) {
      AppSnackBar.showError("Failed to switch membership");
    } finally {
      switchingMembership.value = false;
    }
  }

  /// 🔹 Primary data load (used by Dashboard selection)
  Future<void> loadInitialData() async {
    if (memberships.isNotEmpty) return; // Already loaded once
    return refreshData();
  }

  /// 🔹 Explicit refresh (used by pull-to-refresh)
  Future<void> refreshData() async {
    try {
      isLoading.value = true;
      await Future.wait([loadMemberships(), _loadUser()]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMemberships() async {
    try {
      final items = await _membershipRepo.getMyActiveMemberships();

      final activeId = AuthStorage.activeMembershipId?.trim();
      if (activeId != null && activeId.isNotEmpty) {
        items.sort((a, b) {
          final aMatch = a.id.trim() == activeId;
          final bMatch = b.id.trim() == activeId;
          if (aMatch && !bMatch) return -1;
          if (!aMatch && bMatch) return 1;
          return 0;
        });
      }

      memberships.assignAll(items);

      final active = activeMembership;
      if (active != null && (activeId == null || activeId.isEmpty)) {
        await AuthStorage.setActiveMembershipContext(
          membershipId: active.id,
          organizationId: active.organization.id,
          campusId: active.campus.id,
          roleId: active.role.id,
          role: active.role.category.value,
        );
      }
    } catch (e) {
      // Ignored: failure to load memberships is handled gracefully
    }
  }

  MyActiveMembershipModel? get activeMembership {
    final id = AuthStorage.activeMembershipId?.trim();
    if (id != null && id.isNotEmpty) {
      final match = memberships.firstWhereOrNull((m) => m.id.trim() == id);
      if (match != null) return match;
    }
    return memberships.isNotEmpty ? memberships.first : null;
  }

  Future<void> _loadUser() async {
    final userId = AuthStorage.activeUserId;

    if (userId == null) return;

    try {
      final result = await _authRepo.getMe();
      user.value = UserFullModel.fromJson(result);
    } catch (_) {}
  }
}
