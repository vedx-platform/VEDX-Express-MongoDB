import 'package:get/get.dart';
import 'package:vedx_frontend/shared/enums/vedx_module_enum.dart';
import 'package:vedx_frontend/shared/enums/sort_order_enum.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/organization/domain/repositories/i_organization_repository.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/data/models/permission_profile_model.dart';
import 'package:vedx_frontend/features/permission/data/models/permission_scope.dart';
import 'package:vedx_frontend/features/permission/data/requests/set_permissions_request.dart';
import 'package:vedx_frontend/features/permission/domain/repositories/i_permission_repository.dart';
import 'package:vedx_frontend/features/user/data/models/user_mini_model.dart';
import 'package:vedx_frontend/features/user/domain/repositories/i_user_repository.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

// ─── Edit Scope ──────────────────────────────────────────────────────────────

enum EditScope { none, global, organization, membership }

// ─── Scoped Permission State ─────────────────────────────────────────────────
/// Encapsulates the reactive (target) and snapshot (original) permission maps
/// for a single scope (global, organization, or membership). Eliminates the
/// need to maintain three parallel sets of maps in the controller.

class ScopedPermissionState {
  final RxMap<Permission, bool> targetAllowed = <Permission, bool>{}.obs;
  final RxMap<Permission, Scope> targetScope = <Permission, Scope>{}.obs;
  final Map<Permission, bool> originalAllowed = {};
  final Map<Permission, Scope> originalScope = {};

  /// Populate from an encoded permission mask string.
  void populate(String mask, PermissionCategory category) {
    final (allowed, scopes) = Permission.decodeMask(mask);
    final Map<Permission, bool> newTargetAllowed = {};
    final Map<Permission, Scope> newTargetScope = {};

    originalAllowed.clear();
    originalScope.clear();

    for (final p in Permission.values) {
      if (p.isValidForCategory(category)) {
        final isAllowed = allowed[p] ?? false;
        newTargetAllowed[p] = isAllowed;
        originalAllowed[p] = isAllowed;

        final scope = scopes[p] ?? Scope.self;
        newTargetScope[p] = scope;
        originalScope[p] = scope;
      }
    }

    targetAllowed.assignAll(newTargetAllowed);
    targetScope.assignAll(newTargetScope);
  }

  /// Reset target maps back to original snapshot values.
  void discard() {
    targetAllowed.assignAll(originalAllowed);
    targetScope.assignAll(originalScope);
  }

  /// Clear all maps entirely.
  void clear() {
    targetAllowed.clear();
    targetScope.clear();
    originalAllowed.clear();
    originalScope.clear();
  }

  /// Check if a specific permission has been modified from its original value.
  bool isChanged(Permission p) {
    final origAllowed = originalAllowed[p] ?? false;
    final curAllowed = targetAllowed[p] ?? false;
    if (origAllowed != curAllowed) return true;
    if (curAllowed) {
      final origScope = originalScope[p] ?? Scope.self;
      final curScope = targetScope[p] ?? Scope.self;
      if (origScope != curScope) return true;
    }
    return false;
  }

  /// Encode the current target state into a permission mask string.
  String encodeMask() => Permission.encodeMask(targetAllowed, targetScope);
}

// ─── Controller ──────────────────────────────────────────────────────────────

class PermissionManagementController extends GetxController {
  final String userId;
  final Rx<EditScope> editScope = EditScope.none.obs;

  final IPermissionRepository _permissionRepository =
      Get.find<IPermissionRepository>();
  final IOrganizationRepository _organizationRepository =
      Get.find<IOrganizationRepository>();
  final IUserRepository _userRepository = Get.find<IUserRepository>();

  PermissionManagementController({required this.userId});

  // ─── Target Profile & User Details ──────────────────────────────────────────

  final RxString targetUserId = ''.obs;
  final Rxn<UserMiniModel> targetUser = Rxn<UserMiniModel>();
  final Rxn<OrganizationMiniModel> selectedOrganization = Rxn<OrganizationMiniModel>();
  final Rxn<PermissionProfileModel> permissionProfile =
      Rxn<PermissionProfileModel>();

  // ─── Scoped Permission States ───────────────────────────────────────────────

  final ScopedPermissionState globalState = ScopedPermissionState();
  final ScopedPermissionState organizationState = ScopedPermissionState();
  final ScopedPermissionState membershipState = ScopedPermissionState();

  /// Resolve the correct [ScopedPermissionState] for a given [EditScope].
  ScopedPermissionState stateForScope(EditScope scope) {
    return switch (scope) {
      EditScope.global => globalState,
      EditScope.organization => organizationState,
      EditScope.membership => membershipState,
      EditScope.none => globalState, // fallback, never used for mutations
    };
  }

  // ─── Organization & Membership Selections ──────────────────────────────────

  final RxList<PermissionProfileOrganizationPermission>
  userOrganizationPermissions = <PermissionProfileOrganizationPermission>[].obs;
  final Rxn<PermissionProfileOrganizationPermission>
  selectedOrganizationPermission =
      Rxn<PermissionProfileOrganizationPermission>();

  final RxList<PermissionProfileMembership> userMemberships =
      <PermissionProfileMembership>[].obs;
  final Rxn<PermissionProfileMembership> selectedMembership =
      Rxn<PermissionProfileMembership>();

  // ─── Loading & Search/Filter ───────────────────────────────────────────────

  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final RxList<VedxModule> selectedModules = <VedxModule>[].obs;

  // ─── Backward-compatible alias ─────────────────────────────────────────────
  /// Used by [AppDropdown] as initial selection. Points to [targetUser].
  Rxn<UserMiniModel> get selectedUser => targetUser;

  /// Backward-compatible access to global target maps for direct read.
  RxMap<Permission, bool> get targetAllowed => globalState.targetAllowed;

  @override
  void onInit() {
    super.onInit();
    targetUserId.value = userId;
    loadTargetPermissions();
  }

  // ─── Edit Capability ───────────────────────────────────────────────────────

  bool get isLoggedUserSuperAdmin => AuthStorage.activeRole == 'SUPER_ADMIN';
  bool get canEditGlobal =>
      Permission.userPermissionUpdate.allowed || isLoggedUserSuperAdmin;
  bool get canEditOrganizations =>
      Permission.organizationPermissionUpdate.allowed || isLoggedUserSuperAdmin;
  bool get canEditMemberships =>
      Permission.membershipPermissionUpdate.allowed || isLoggedUserSuperAdmin;

  /// Whether the logged-in user can edit the given scope.
  bool canEditScope(EditScope scope) {
    return switch (scope) {
      EditScope.global => canEditGlobal,
      EditScope.organization => canEditOrganizations,
      EditScope.membership => canEditMemberships,
      EditScope.none => false,
    };
  }

  /// Whether the user can currently modify permissions in the given scope
  /// (scope must be active for editing).
  bool canModifyPermission(Permission p, EditScope scope) {
    return canEditScope(scope) && editScope.value == scope;
  }

  /// Get the maximum scope the logged-in user can assign for a given permission.
  Scope maxAssignableScope(Permission p) {
    if (isLoggedUserSuperAdmin) return Scope.system;
    if (!p.allowed) return Scope.self;
    return p.scope;
  }

  /// Get list of scopes assignable by the logged-in user for a given permission.
  List<Scope> getAssignableScopes(Permission p, PermissionCategory category) {
    final maxScope = maxAssignableScope(p);
    final allowedScopes = p.getScopesForCategory(category);
    return allowedScopes.where((s) => s.value <= maxScope.value).toList();
  }

  // ─── Data Fetching ─────────────────────────────────────────────────────────

  /// Fetch users paginated for selection dropdown.
  Future<PaginatedResponse<UserMiniModel>> fetchUsers({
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

    return await _userRepository.listMini(queryParameters: params);
  }

  /// Fetch organizations paginated for selection dropdown.
  Future<PaginatedResponse<OrganizationMiniModel>> fetchOrganizations({
    String? cursor,
    String? search,
    Map<String, dynamic>? filters,
    SortOrder? sortOrder,
  }) async {
    return await _organizationRepository.listMini(
      cursor: cursor,
      search: search,
      filters: filters,
      sortOrder: sortOrder,
    );
  }

  /// Select user to manage permissions.
  void selectUser(UserMiniModel user) {
    if (editScope.value != EditScope.none) {
      AppSnackBar.showWarning("Please save or discard current changes first.");
      return;
    }
    targetUser.value = user;
    targetUserId.value = user.id;
    loadTargetPermissions();
  }

  /// Load the current permission profile for the target user.
  Future<void> loadTargetPermissions() async {
    isLoading.value = true;
    try {
      final response = await _permissionRepository.getPermissionProfile(
        targetUserId.value,
      );
      if (response.success && response.data != null) {
        final profile = PermissionProfileModel.fromJson(response.data);
        permissionProfile.value = profile;
        targetUser.value = profile.user;

        // 1. Populate Global permissions
        globalState.populate(profile.global, PermissionCategory.user);

        // 2. Populate Organizations list
        userOrganizationPermissions.assignAll(profile.organizationPermissions);
        if (userOrganizationPermissions.isNotEmpty) {
          final currentSelectedId =
              selectedOrganization.value?.id ??
              selectedOrganizationPermission.value?.organization.id;
          final match = userOrganizationPermissions.firstWhereOrNull(
            (o) => o.organization.id == currentSelectedId,
          );
          selectOrganizationPermission(
            match ?? userOrganizationPermissions.first,
          );
        } else {
          selectedOrganizationPermission.value = null;
          selectedOrganization.value = null;
          organizationState.clear();
        }

        // 3. Populate Memberships list
        userMemberships.assignAll(profile.memberships);
        if (userMemberships.isNotEmpty) {
          final currentSelectedId = selectedMembership.value?.membership.id;
          final match = userMemberships.firstWhereOrNull(
            (m) => m.membership.id == currentSelectedId,
          );
          selectMembership(match ?? userMemberships.first);
        } else {
          selectedMembership.value = null;
          membershipState.clear();
        }
      }
    } catch (e) {
      AppSnackBar.showError("Failed to load permissions profile: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ─── Selection ─────────────────────────────────────────────────────────────

  /// Select organization to view/edit permissions.
  void selectOrganizationPermission(
    PermissionProfileOrganizationPermission op,
  ) {
    selectedOrganizationPermission.value = op;
    selectedOrganization.value = op.organization;
    organizationState.populate(op.permissions, PermissionCategory.membership);
  }

  /// Select membership to view/edit permissions.
  void selectMembership(PermissionProfileMembership m) {
    selectedMembership.value = m;
    membershipState.populate(m.permissions, PermissionCategory.membership);
  }

  // ─── Permission Toggles & Scope Updates ────────────────────────────────────

  /// Get the [PermissionCategory] for a given [EditScope].
  PermissionCategory _categoryForScope(EditScope scope) {
    return scope == EditScope.global
        ? PermissionCategory.user
        : PermissionCategory.membership;
  }

  /// Toggle a permission on/off within the given scope.
  void togglePermission(Permission p, EditScope scope, bool allowed) {
    if (!canModifyPermission(p, scope)) return;
    final state = stateForScope(scope);
    state.targetAllowed[p] = allowed;

    if (allowed) {
      final assignable = getAssignableScopes(p, _categoryForScope(scope));
      if (assignable.isNotEmpty &&
          (state.targetScope[p] == null ||
              !assignable.contains(state.targetScope[p]))) {
        state.targetScope[p] = assignable.last;
      }
    }
  }

  /// Update the scope level for a permission within the given edit scope.
  void updateScope(Permission p, EditScope scope, Scope newScope) {
    if (!canModifyPermission(p, scope)) return;
    if (newScope.value > maxAssignableScope(p).value) return;
    stateForScope(scope).targetScope[p] = newScope;
  }

  // ─── Unified Accessors ─────────────────────────────────────────────────────

  bool isPermissionAllowed(Permission p, EditScope scope) =>
      stateForScope(scope).targetAllowed[p] ?? false;

  Scope getPermissionScope(Permission p, EditScope scope) =>
      stateForScope(scope).targetScope[p] ?? Scope.self;

  Scope? getOriginalScope(Permission p, EditScope scope) =>
      stateForScope(scope).originalScope[p];

  bool getOriginalAllowed(Permission p, EditScope scope) =>
      stateForScope(scope).originalAllowed[p] ?? false;

  bool isPermissionChanged(Permission p, EditScope scope) =>
      stateForScope(scope).isChanged(p);

  // ─── Edit Lifecycle ────────────────────────────────────────────────────────

  void startEditing(EditScope scope) {
    if (editScope.value != EditScope.none) {
      AppSnackBar.showWarning("Please save or discard current changes first.");
      return;
    }
    editScope.value = scope;
  }

  void discardActiveChanges() {
    final scope = editScope.value;
    if (scope != EditScope.none) {
      stateForScope(scope).discard();
    }
    editScope.value = EditScope.none;
    AppSnackBar.showInfo("Changes discarded");
  }

  // ─── Add/Delete Custom Overrides ───────────────────────────────────────────

  void addOrganizationOverride(OrganizationMiniModel organization) {
    if (userOrganizationPermissions.any((op) => op.organization.id == organization.id)) {
      return;
    }
    final newOp = PermissionProfileOrganizationPermission(
      organization: organization,
      permissions: "0",
    );
    userOrganizationPermissions.add(newOp);
    selectOrganizationPermission(newOp);
  }

  Future<bool> deleteOrganizationOverride(String organizationId) async {
    isLoading.value = true;
    try {
      final response = await _permissionRepository
          .removeOrganizationPermissions(targetUserId.value, organizationId);
      if (response.success) {
        AppSnackBar.showSuccess("Organization custom override deleted");
        selectedOrganization.value = null;
        await loadTargetPermissions();
        return true;
      }
      return false;
    } catch (e) {
      AppSnackBar.showError("Failed to delete organization override: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> deleteMembershipOverride(String membershipId) async {
    isLoading.value = true;
    try {
      final response = await _permissionRepository.removeMembershipPermissions(
        membershipId,
      );
      if (response.success) {
        AppSnackBar.showSuccess("Membership custom override deleted");
        await loadTargetPermissions();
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

  // ─── Change Tracking & Saving ──────────────────────────────────────────────

  List<PermissionChange> getChangesForScope(EditScope scope) {
    final state = stateForScope(scope);
    final List<PermissionChange> changes = [];
    for (final p in Permission.values) {
      if (state.isChanged(p)) {
        changes.add(
          PermissionChange(
            permission: p,
            originalAllowed: state.originalAllowed[p] ?? false,
            currentAllowed: state.targetAllowed[p] ?? false,
            originalScope: state.originalScope[p] ?? Scope.self,
            currentScope: state.targetScope[p] ?? Scope.self,
            targetName: _targetNameForScope(scope),
            categoryLabel: _categoryLabelForScope(scope),
          ),
        );
      }
    }
    return changes;
  }

  String _targetNameForScope(EditScope scope) {
    return switch (scope) {
      EditScope.global => 'Global',
      EditScope.organization =>
        selectedOrganizationPermission.value?.organization.name ??
            'Organization',
      EditScope.membership =>
        selectedMembership.value?.campus.name ??
            selectedMembership.value?.organization.name ??
            'Membership',
      EditScope.none => '',
    };
  }

  String _categoryLabelForScope(EditScope scope) {
    return switch (scope) {
      EditScope.global => 'Global',
      EditScope.organization => 'Organization',
      EditScope.membership => 'Membership',
      EditScope.none => '',
    };
  }

  Future<bool> saveActivePermission() async {
    final scope = editScope.value;
    if (scope == EditScope.none) return false;

    isLoading.value = true;
    try {
      final state = stateForScope(scope);
      final maskStr = state.encodeMask();
      bool success = false;

      switch (scope) {
        case EditScope.global:
          final response = await _permissionRepository.setGlobalPermissions(
            targetUserId.value,
            SetPermissionsRequest(permissions: maskStr),
          );
          success = response.success;
          break;
        case EditScope.organization:
          if (selectedOrganizationPermission.value == null) break;
          final response = await _permissionRepository
              .setOrganizationPermissions(
                targetUserId.value,
                selectedOrganizationPermission.value!.organization.id,
                SetPermissionsRequest(permissions: maskStr),
              );
          success = response.success;
          break;
        case EditScope.membership:
          if (selectedMembership.value == null) break;
          final response = await _permissionRepository.setMembershipPermissions(
            selectedMembership.value!.membership.id,
            SetPermissionsRequest(permissions: maskStr),
          );
          success = response.success;
          break;
        case EditScope.none:
          break;
      }

      if (success) {
        AppSnackBar.showSuccess("Permissions saved successfully");
        editScope.value = EditScope.none;
        await loadTargetPermissions();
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
}

// ─── Permission Change Model ─────────────────────────────────────────────────

class PermissionChange {
  final Permission permission;
  final bool originalAllowed;
  final bool currentAllowed;
  final Scope originalScope;
  final Scope currentScope;
  final String targetName;
  final String categoryLabel;

  const PermissionChange({
    required this.permission,
    required this.originalAllowed,
    required this.currentAllowed,
    required this.originalScope,
    required this.currentScope,
    required this.targetName,
    required this.categoryLabel,
  });
}
