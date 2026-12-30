import 'package:get/get.dart';
import 'package:vedx_frontend/shared/enums/sort_order_enum.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/membership/data/models/membership_mini_model.dart';
import 'package:vedx_frontend/features/membership/domain/repositories/i_membership_repository.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/data/models/permission_scope.dart';
import 'package:vedx_frontend/features/permission/data/requests/set_permissions_request.dart';
import 'package:vedx_frontend/features/permission/domain/repositories/i_permission_repository.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/permission_management_controller.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

class MembershipPermissionManagementController
    extends PermissionManagementController {
  final IMembershipRepository _membershipRepository =
      Get.find<IMembershipRepository>();
  final IPermissionRepository _permissionRepository =
      Get.find<IPermissionRepository>();

  final Rxn<MembershipMiniModel> activeMembership = Rxn<MembershipMiniModel>();

  MembershipPermissionManagementController()
    : super(userId: AuthStorage.activeUserId ?? '');

  // ─── Data Fetching ─────────────────────────────────────────────────────────

  /// Fetch memberships paginated for selection dropdown.
  Future<PaginatedResponse<MembershipMiniModel>> fetchMemberships({
    String? cursor,
    String? search,
    Map<String, dynamic>? filters,
    SortOrder? sortOrder,
  }) async {
    final Map<String, dynamic> params = {};
    if (cursor != null) params['cursor'] = cursor;
    if (search != null) params['search'] = search;
    if (filters != null) params.addAll(filters);
    if (sortOrder != null) params['sortOrder'] = sortOrder.name;

    return await _membershipRepository.listMini(queryParameters: params);
  }

  /// Select membership to view/edit permissions.
  void selectActiveMembership(MembershipMiniModel m) {
    if (editScope.value != EditScope.none) {
      AppSnackBar.showWarning("Please save or discard current changes first.");
      return;
    }
    activeMembership.value = m;
    loadMembershipPermissions();
  }

  /// Load the current permissions for the selected membership.
  Future<void> loadMembershipPermissions() async {
    final m = activeMembership.value;
    if (m == null) return;

    isLoading.value = true;
    try {
      final response = await _permissionRepository.getMembershipPermissions(
        m.id,
      );
      if (response.success && response.data != null) {
        final data = response.data;
        final String mask = data['permissions'] ?? '0';
        membershipState.populate(mask, PermissionCategory.membership);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to load membership permissions: $e");
    } finally {
      isLoading.value = false;
    }
  }

  @override
  Future<void> loadTargetPermissions() async {
    await loadMembershipPermissions();
  }

  // ─── Edit Lifecycle & Saving ──────────────────────────────────────────────

  @override
  Future<bool> saveActivePermission() async {
    final m = activeMembership.value;
    if (m == null) return false;

    isLoading.value = true;
    try {
      final maskStr = membershipState.encodeMask();
      final response = await _permissionRepository.setMembershipPermissions(
        m.id,
        SetPermissionsRequest(permissions: maskStr),
      );
      if (response.success) {
        AppSnackBar.showSuccess("Permissions saved successfully");
        editScope.value = EditScope.none;
        await loadMembershipPermissions();
        return true;
      }
      return false;
    } catch (e) {
      AppSnackBar.showError("Failed to save permissions: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  @override
  Future<bool> deleteMembershipOverride(String membershipId) async {
    isLoading.value = true;
    try {
      final response = await _permissionRepository.removeMembershipPermissions(
        membershipId,
      );
      if (response.success) {
        AppSnackBar.showSuccess("Membership custom overrides deleted");
        editScope.value = EditScope.none;
        await loadMembershipPermissions();
        return true;
      }
      return false;
    } catch (e) {
      AppSnackBar.showError("Failed to delete membership override: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  @override
  List<PermissionChange> getChangesForScope(EditScope scope) {
    if (scope != EditScope.membership) return [];

    final List<PermissionChange> changes = [];
    for (final p in Permission.values) {
      if (membershipState.isChanged(p)) {
        changes.add(
          PermissionChange(
            permission: p,
            originalAllowed: membershipState.originalAllowed[p] ?? false,
            currentAllowed: membershipState.targetAllowed[p] ?? false,
            originalScope: membershipState.originalScope[p] ?? Scope.self,
            currentScope: membershipState.targetScope[p] ?? Scope.self,
            targetName: activeMembership.value?.name ?? 'Membership',
            categoryLabel: 'Membership',
          ),
        );
      }
    }
    return changes;
  }
}
