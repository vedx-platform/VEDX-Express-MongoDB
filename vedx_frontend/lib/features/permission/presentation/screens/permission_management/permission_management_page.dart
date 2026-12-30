import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/shared/enums/vedx_module_enum.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/data/models/permission_profile_model.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/permission_management_controller.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/widgets/permission_change_item.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/widgets/permission_module_group.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/widgets/permission_profile_card.dart';
import 'package:vedx_frontend/features/user/data/models/user_mini_model.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/divider.dart';
import 'package:vedx_frontend/shared/components/dropdown.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/components/tab_bar.dart';
import 'package:vedx_frontend/shared/components/bottom_sheet.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';

// ─── Gradient Color Constants ────────────────────────────────────────────────

const _kGlobalGradient = [Color(0xFF3F51B5), Color(0xFF5C6BC0)];
const _kGlobalShadow = Color(0xFF3F51B5);
const _kOrgGradient = [Color(0xFF00796B), Color(0xFF26A69A)];
const _kOrgShadow = Color(0xFF00796B);
const _kMembershipGradient = [Color(0xFFC2185B), Color(0xFFEC407A)];
const _kMembershipShadow = Color(0xFFC2185B);

// ─── Page ────────────────────────────────────────────────────────────────────

class PermissionManagementPage extends StatefulWidget {
  const PermissionManagementPage({super.key});

  @override
  State<PermissionManagementPage> createState() =>
      _PermissionManagementPageState();
}

class _PermissionManagementPageState extends State<PermissionManagementPage>
    with SingleTickerProviderStateMixin {
  late final String userId;
  late final String controllerTag;
  late final PermissionManagementController controller;
  late final TabController _tabController;
  int _activeTabIndex = 0;
  final TextEditingController _globalSearchController = TextEditingController();
  final TextEditingController _orgSearchController = TextEditingController();
  final TextEditingController _membershipSearchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is Map) {
      userId = args['userId'] ?? AuthStorage.activeUserId ?? '';
    } else if (args is String) {
      userId = args;
    } else {
      userId = AuthStorage.activeUserId ?? '';
    }

    controllerTag = userId;

    controller = Get.find<PermissionManagementController>(tag: controllerTag);

    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        final targetIndex = _tabController.index;
        final currentScope = controller.editScope.value;
        if (currentScope != EditScope.none &&
            _getScopeForIndex(targetIndex) != currentScope) {
          final previousIndex = _activeTabIndex;
          _tabController.index = previousIndex;
          _handleTabChangeInterception(targetIndex, previousIndex);
        }
      } else {
        setState(() {
          _activeTabIndex = _tabController.index;
          controller.searchQuery.value = _searchControllerForIndex(
            _activeTabIndex,
          ).text;
        });
      }
    });
  }

  EditScope _getScopeForIndex(int index) {
    return switch (index) {
      0 => EditScope.global,
      1 => EditScope.organization,
      _ => EditScope.membership,
    };
  }

  TextEditingController _searchControllerForIndex(int index) {
    return switch (index) {
      0 => _globalSearchController,
      1 => _orgSearchController,
      _ => _membershipSearchController,
    };
  }

  @override
  void dispose() {
    _globalSearchController.dispose();
    _orgSearchController.dispose();
    _membershipSearchController.dispose();
    _tabController.dispose();
    Get.delete<PermissionManagementController>(tag: controllerTag);
    super.dispose();
  }

  // ─── Tab Change Interception ─────────────────────────────────────────────

  Future<void> _handleTabChangeInterception(
    int targetIndex,
    int previousIndex,
  ) async {
    final action = await _showSaveDiscardPrompt(context);
    if (!mounted) return;
    if (action == 'save') {
      final changes = controller.getChangesForScope(controller.editScope.value);
      if (changes.isEmpty) {
        controller.editScope.value = EditScope.none;
        _tabController.animateTo(targetIndex);
        return;
      }

      final confirmed = await _showChangesConfirmationSheet(changes);
      if (confirmed == true) {
        final saved = await controller.saveActivePermission();
        if (saved) {
          _tabController.animateTo(targetIndex);
        }
      }
    } else if (action == 'discard') {
      controller.discardActiveChanges();
      _tabController.animateTo(targetIndex);
    }
  }

  Future<String?> _showSaveDiscardPrompt(BuildContext context) async {
    return await AppDialog.showCustom<String>(
      context: context,
      title: 'Unsaved Changes',
      content:
          'You have unsaved permission changes. What would you like to do?',
      icon: Icons.warning_amber_rounded,
      color: AppColors.warning(context),
      barrierDismissible: false,
      showCancelButton: false,
      showConfirmButton: false,
      actionsPadding: EdgeInsets.zero,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.outlined,
                  size: AppButtonSize.medium,
                  label: 'Cancel',
                  onPressed: () => Navigator.pop(context, 'cancel'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.outlined,
                  size: AppButtonSize.medium,
                  label: 'Discard',
                  color: Theme.of(context).colorScheme.error,
                  onPressed: () => Navigator.pop(context, 'discard'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.filled,
                  size: AppButtonSize.medium,
                  label: 'Save',
                  onPressed: () => Navigator.pop(context, 'save'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  /// Shared confirmation bottom sheet — used by both tab-change interception
  /// and the direct save action.
  Future<bool?> _showChangesConfirmationSheet(List<PermissionChange> changes) {
    return AppBottomSheet.show<bool>(
      context: context,
      title: 'Confirm Changes',
      subtitle: 'Are you sure you want to apply the following changes?',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: AppSpacing.xl,
                backgroundColor: AppColors.warning(
                  context,
                ).withValues(alpha: 0.15),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: AppSpacing.xl,
                  color: AppColors.warning(context),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              const Expanded(
                child: AppText.bodyMedium(
                  'Please review the changes below before confirming.',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.4,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < changes.length; i++) ...[
                    PermissionChangeItem(change: changes[i]),
                    if (i < changes.length - 1) const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.outlined,
                  label: 'Cancel',
                  onPressed: () => Navigator.pop(context, false),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.filled,
                  color: AppColors.warning(context),
                  label: 'Confirm',
                  onPressed: () => Navigator.pop(context, true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmAndSave(EditScope scope) async {
    final changes = controller.getChangesForScope(scope);
    if (changes.isEmpty) {
      controller.editScope.value = EditScope.none;
      AppSnackBar.showInfo("No changes detected");
      return;
    }

    final confirmed = await _showChangesConfirmationSheet(changes);
    if (confirmed == true) {
      await controller.saveActivePermission();
    }
  }

  // ─── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Permission Management', actions: []),
      body: AppTabBar(
        controller: _tabController,
        tabTitles: const ['Global', 'Organizations', 'Memberships'],
        icons: const [Icons.public, Icons.business, Icons.badge_outlined],
        tabContent: [
          _buildGlobalTab(context),
          _buildOrganizationsTab(context),
          _buildMembershipsTab(context),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  GLOBAL TAB
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildGlobalTab(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value &&
          controller.permissionProfile.value == null) {
        return const Center(child: CircularProgressIndicator());
      }

      final query = controller.searchQuery.value.toLowerCase();
      final selectedModules = controller.selectedModules;

      final grouped = _getFilteredGroupedPermissions(
        category: PermissionCategory.user,
        query: query,
        selectedModules: selectedModules,
      );

      final sortedModules = grouped.keys.toList()
        ..sort((a, b) => a.label.compareTo(b.label));

      final readOnly =
          !controller.canEditGlobal ||
          controller.editScope.value != EditScope.global;

      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          // User profile card
          if (controller.targetUser.value != null) ...[
            _buildUserCard(context, controller.targetUser.value!),
            const SizedBox(height: AppSpacing.xl),
          ],

          Row(
            children: [
              AppText.headlineSmall("Permissions"),
              const SizedBox(width: 8),
              Expanded(
                child: AppDivider(dashColor: AppColors.outline(context)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildLocalSearchAndFilter(context, _globalSearchController),

          const SizedBox(height: AppSpacing.xl),

          if (grouped.isEmpty)
            _buildEmptyState(context)
          else
            ...sortedModules.map((module) {
              final permissions = grouped[module]!;
              return PermissionModuleGroup(
                controller: controller,
                module: module,
                permissions: permissions,
                readOnly: readOnly,
                category: PermissionCategory.user,
                scope: EditScope.global,
              );
            }),
        ],
      );
    });
  }

  Widget _buildUserCard(BuildContext context, UserMiniModel user) {
    final isEditing = controller.editScope.value != EditScope.none;

    return PermissionProfileCard(
      gradientColors: _kGlobalGradient,
      shadowColor: _kGlobalShadow,
      avatar: AppAvatar(
        source: user.avatarUrl,
        fallback: user.name,
        size: AppAvatarSize.md,
      ),
      detailsColumn: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                user.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
              if (user.isVerified) ...[
                const SizedBox(width: 4),
                const Icon(Icons.verified, color: Colors.white, size: 16),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '@${user.username}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
            ),
          ),
        ],
      ),
      statusBadge: user.status.name.toLowerCase() != 'active'
          ? _buildWhiteStatusBadge(user.status.label)
          : const SizedBox.shrink(),
      trailingAction: AppDropdown<UserMiniModel>(
        label: 'Select User',
        paginatedFetcher: controller.fetchUsers,
        labelBuilder: (u) => u.name,
        descriptionBuilder: (u) => '@${u.username}',
        leadingBuilder: (u) => u.avatarUrl,
        initialValue: user,
        enabled: !isEditing,
        onChanged: (u) {
          if (u != null) {
            controller.selectUser(u);
          }
        },
        itemBuilder: (context, item, isSelected, onTap) {
          return InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 8.0,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary(context).withValues(alpha: 0.08)
                    : Colors.transparent,
                borderRadius: AppRadius.md,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary(context)
                      : AppColors.outlineVariant(context),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  AppAvatar(source: item.avatarUrl, fallback: item.name),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: AppText.labelLarge(
                                item.name,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                                fontSize: 14,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.isVerified) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.verified,
                                size: 14,
                                color: AppColors.success(context),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        AppText.labelSmall(
                          '@${item.username}',
                          color: AppColors.onSurfaceVariant(context),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      Icons.check_circle,
                      color: AppColors.primary(context),
                      size: 22,
                    )
                  else
                    Icon(
                      Icons.radio_button_off,
                      color: AppColors.outline(context),
                      size: 22,
                    ),
                ],
              ),
            ),
          );
        },
        customTriggerBuilder: (context, selected, errorText, openBottomSheet) {
          return InkWell(
            onTap: openBottomSheet,
            child: const Icon(
              Icons.expand_more_rounded,
              color: Colors.white,
              size: 24,
            ),
          );
        },
      ),
      cardActions: _buildCardActions(
        context: context,
        scope: EditScope.global,
        onEdit: () => controller.startEditing(EditScope.global),
        onSave: () => _confirmAndSave(EditScope.global),
        onDiscard: () => controller.discardActiveChanges(),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  ORGANIZATIONS TAB
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildOrganizationsTab(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value &&
          controller.userOrganizationPermissions.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      final op = controller.selectedOrganizationPermission.value;

      return RefreshIndicator(
        onRefresh: () => controller.loadTargetPermissions(),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (op != null) ...[
              _buildOrganizationCard(context, op),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  AppText.headlineSmall("Permissions"),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppDivider(dashColor: AppColors.outline(context)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildLocalSearchAndFilter(context, _orgSearchController),
              const SizedBox(height: AppSpacing.xl),

              ..._buildScopedPermissionsList(
                context,
                scope: EditScope.organization,
                category: PermissionCategory.membership,
                canEdit: controller.canEditOrganizations,
              ),
            ] else ...[
              _buildNoSelectionPlaceholder(
                context,
                icon: Icons.business,
                message: 'No organization override selected',
                description:
                    'Add a new organization override to begin customizing permissions.',
              ),
              const SizedBox(height: 16),
              if (controller.canEditOrganizations)
                Center(
                  child: AppDropdown<OrganizationMiniModel>(
                    label: 'Add Organization Override',
                    paginatedFetcher: controller.fetchOrganizations,
                    labelBuilder: (org) => org.name,
                    descriptionBuilder: (org) => 'Code: ${org.code}',
                    leadingBuilder: (org) => org.logoUrl,
                    initialValue: null,
                    onChanged: (org) {
                      if (org != null) {
                        final match = controller.userOrganizationPermissions
                            .firstWhereOrNull(
                              (p) => p.organization.id == org.id,
                            );
                        if (match != null) {
                          controller.selectOrganizationPermission(match);
                        } else {
                          controller.addOrganizationOverride(org);
                        }
                      }
                    },
                    itemBuilder: (context, item, isSelected, onTap) {
                      return InkWell(
                        onTap: onTap,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 8.0,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary(
                                    context,
                                  ).withValues(alpha: 0.08)
                                : Colors.transparent,
                            borderRadius: AppRadius.md,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary(context)
                                  : AppColors.outlineVariant(context),
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              AppAvatar(
                                source: item.logoUrl,
                                fallback: item.name,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: AppText.labelLarge(
                                            item.name,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.w600,
                                            fontSize: 14,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (item.verified) ...[
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.verified,
                                            size: 14,
                                            color: AppColors.success(context),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    AppText.labelSmall(
                                      item.code,
                                      color: AppColors.onSurfaceVariant(
                                        context,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    customTriggerBuilder:
                        (context, selected, errorText, openBottomSheet) {
                          return FilledButton.icon(
                            onPressed: openBottomSheet,
                            icon: const Icon(Icons.add),
                            label: const Text('Add Organization Override'),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                        },
                  ),
                ),
            ],
            const SizedBox(height: 8),
          ],
        ),
      );
    });
  }

  Widget _buildOrganizationCard(
    BuildContext context,
    PermissionProfileOrganizationPermission op,
  ) {
    final canEdit = controller.canEditOrganizations;
    final isEditing = controller.editScope.value != EditScope.none;

    return PermissionProfileCard(
      gradientColors: _kOrgGradient,
      shadowColor: _kOrgShadow,
      avatar: AppAvatar(
        source: op.organization.logoUrl,
        fallback: op.organization.name,
        size: AppAvatarSize.md,
      ),
      detailsColumn: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  op.organization.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (op.organization.verified) ...[
                const SizedBox(width: 4),
                const Icon(Icons.verified, color: Colors.white, size: 16),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Code: ${op.organization.code}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
            ),
          ),
        ],
      ),
      statusBadge: op.organization.status.name.toLowerCase() != 'active'
          ? _buildWhiteStatusBadge(op.organization.status.label)
          : const SizedBox.shrink(),
      trailingAction: AppDropdown<OrganizationMiniModel>(
        label: 'Organization Override',
        paginatedFetcher: controller.fetchOrganizations,
        labelBuilder: (org) => org.name,
        descriptionBuilder: (org) => 'Code: ${org.code}',
        leadingBuilder: (org) => org.logoUrl,
        initialValue: controller.selectedOrganization.value,
        enabled: !isEditing,
        onChanged: (org) {
          if (org != null) {
            final match = controller.userOrganizationPermissions
                .firstWhereOrNull((p) => p.organization.id == org.id);
            if (match != null) {
              controller.selectOrganizationPermission(match);
            } else {
              controller.addOrganizationOverride(org);
            }
          }
        },
        itemBuilder: (context, item, isSelected, onTap) {
          return InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 8.0,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary(context).withValues(alpha: 0.08)
                    : Colors.transparent,
                borderRadius: AppRadius.md,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary(context)
                      : AppColors.outlineVariant(context),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  AppAvatar(source: item.logoUrl, fallback: item.name),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: AppText.labelLarge(
                                item.name,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                                fontSize: 14,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.verified) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.verified,
                                size: 14,
                                color: AppColors.success(context),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        AppText.labelSmall(
                          item.code,
                          color: AppColors.onSurfaceVariant(context),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      Icons.check_circle,
                      color: AppColors.primary(context),
                      size: 22,
                    )
                  else
                    Icon(
                      Icons.radio_button_off,
                      color: AppColors.outline(context),
                      size: 22,
                    ),
                ],
              ),
            ),
          );
        },
        customTriggerBuilder: (context, selected, errorText, openBottomSheet) {
          return InkWell(
            onTap: openBottomSheet,
            child: const Icon(
              Icons.expand_more_rounded,
              color: Colors.white,
              size: 24,
            ),
          );
        },
      ),
      cardActions: _buildCardActions(
        context: context,
        scope: EditScope.organization,
        onEdit: () => controller.startEditing(EditScope.organization),
        onSave: () => _confirmAndSave(EditScope.organization),
        onDiscard: () => controller.discardActiveChanges(),
        leadingAction: (canEdit && !isEditing)
            ? TextButton.icon(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.white,
                  size: 16,
                ),
                label: const Text(
                  'Delete Override',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),

                onPressed: () async {
                  final confirm = await AppBottomSheet.show<bool>(
                    context: context,
                    title: 'Delete Override?',
                    subtitle:
                        'Are you sure you want to completely remove custom organization-level permissions for ${op.organization.name}?',
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                variant: AppButtonVariant.outlined,
                                label: 'Cancel',
                                onPressed: () => Navigator.pop(context, false),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: AppButton(
                                variant: AppButtonVariant.filled,
                                color: AppColors.error(context),
                                label: 'Delete',
                                onPressed: () => Navigator.pop(context, true),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    controller.deleteOrganizationOverride(op.organization.id);
                  }
                },
              )
            : null,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  MEMBERSHIPS TAB
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildMembershipsTab(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.userMemberships.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      final m = controller.selectedMembership.value;

      return RefreshIndicator(
        onRefresh: () => controller.loadTargetPermissions(),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (m != null) ...[
              _buildMembershipCard(context, m),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  AppText.headlineSmall("Permissions"),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppDivider(dashColor: AppColors.outline(context)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildLocalSearchAndFilter(context, _membershipSearchController),
              const SizedBox(height: AppSpacing.xl),
              ..._buildScopedPermissionsList(
                context,
                scope: EditScope.membership,
                category: PermissionCategory.membership,
                canEdit: controller.canEditMemberships,
              ),
            ] else ...[
              _buildNoSelectionPlaceholder(
                context,
                icon: Icons.badge_outlined,
                message: 'No membership custom override selected',
                description:
                    'Add a new membership override to begin customizing permissions.',
              ),
              const SizedBox(height: 16),
              if (controller.canEditMemberships)
                Center(
                  child: AppDropdown<PermissionProfileMembership>(
                    label: 'Add Membership Override',
                    items: controller.userMemberships.toList(),
                    labelBuilder: (m) => m.campus.name,
                    descriptionBuilder: (m) =>
                        'Role: ${m.role?.name ?? 'No Role'}',
                    leadingBuilder: (m) =>
                        m.membership.avatarUrl ?? m.campus.logoUrl,
                    initialValue: null,
                    onChanged: (m) {
                      if (m != null) {
                        controller.selectMembership(m);
                      }
                    },
                    customTriggerBuilder:
                        (context, selected, errorText, openBottomSheet) {
                          return FilledButton.icon(
                            onPressed: openBottomSheet,
                            icon: const Icon(Icons.add),
                            label: const Text('Add Membership Override'),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: CircleBorder(),
                            ),
                          );
                        },
                  ),
                ),
            ],
            const SizedBox(height: 8),
          ],
        ),
      );
    });
  }

  Widget _buildMembershipCard(
    BuildContext context,
    PermissionProfileMembership m,
  ) {
    final canEdit = controller.canEditMemberships;
    final isEditing = controller.editScope.value != EditScope.none;
    final hasOverride = m.permissions != '0';

    return PermissionProfileCard(
      gradientColors: _kMembershipGradient,
      shadowColor: _kMembershipShadow,
      avatar: AppAvatar(
        source: m.membership.avatarUrl,
        fallback: m.campus.name,
        size: AppAvatarSize.md,
      ),
      detailsColumn: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            m.campus.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            'Org: ${m.organization.name}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            'Role: ${m.role?.name ?? 'No Role'} | Code: ${m.membership.code}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 11,
            ),
          ),
        ],
      ),
      statusBadge: m.membership.status.name.toLowerCase() != 'active'
          ? _buildWhiteStatusBadge(m.membership.status.label)
          : const SizedBox.shrink(),
      trailingAction: AppDropdown<PermissionProfileMembership>(
        label: 'Membership Override',
        items: controller.userMemberships.toList(),
        labelBuilder: (membership) => membership.campus.name,
        descriptionBuilder: (membership) => 'Role: ${membership.role?.name ?? 'No Role'}',
        leadingBuilder: (membership) => membership.membership.avatarUrl ?? membership.campus.logoUrl,
        initialValue: controller.selectedMembership.value,
        enabled: !isEditing,
        onChanged: (membership) {
          if (membership != null) {
            controller.selectMembership(membership);
          }
        },
        customTriggerBuilder: (context, selected, errorText, openBottomSheet) {
          return InkWell(
            onTap: openBottomSheet,
            child: const Icon(
              Icons.expand_more_rounded,
              color: Colors.white,
              size: 24,
            ),
          );
        },
      ),
      cardActions: _buildCardActions(
        context: context,
        scope: EditScope.membership,
        onEdit: () => controller.startEditing(EditScope.membership),
        onSave: () => _confirmAndSave(EditScope.membership),
        onDiscard: () => controller.discardActiveChanges(),
        leadingAction: (canEdit && hasOverride && !isEditing)
            ? TextButton.icon(
                icon: const Icon(
                  Icons.restore_rounded,
                  color: Colors.white,
                  size: 16,
                ),
                label: const Text(
                  'Reset Permissions',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),

                onPressed: () async {
                  final confirm = await AppBottomSheet.show<bool>(
                    context: context,
                    title: 'Reset Custom Permissions?',
                    subtitle:
                        'Are you sure you want to reset custom overrides for this membership? This will restore permissions to the default role configuration.',
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                variant: AppButtonVariant.outlined,
                                label: 'Cancel',
                                onPressed: () => Navigator.pop(context, false),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: AppButton(
                                variant: AppButtonVariant.filled,
                                color: AppColors.warning(context),
                                label: 'Reset',
                                onPressed: () => Navigator.pop(context, true),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    controller.deleteMembershipOverride(m.membership.id);
                  }
                },
              )
            : null,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  SHARED BUILDERS
  // ═══════════════════════════════════════════════════════════════════════════

  /// Unified permissions list builder — replaces the near-identical
  /// `_buildOrganizationPermissionsList` and `_buildMembershipPermissionsList`.
  List<Widget> _buildScopedPermissionsList(
    BuildContext context, {
    required EditScope scope,
    required PermissionCategory category,
    required bool canEdit,
  }) {
    final query = controller.searchQuery.value.toLowerCase();
    final selectedModules = controller.selectedModules;

    final grouped = _getFilteredGroupedPermissions(
      category: category,
      query: query,
      selectedModules: selectedModules,
    );

    if (grouped.isEmpty) {
      return [_buildEmptyState(context)];
    }

    final sortedModules = grouped.keys.toList()
      ..sort((a, b) => a.label.compareTo(b.label));

    final readOnly = !canEdit || controller.editScope.value != scope;

    return sortedModules.map((module) {
      final permissions = grouped[module]!;
      return PermissionModuleGroup(
        controller: controller,
        module: module,
        permissions: permissions,
        readOnly: readOnly,
        category: category,
        scope: scope,
      );
    }).toList();
  }

  /// Card action buttons (Edit / Save+Discard) — shared across all 3 cards.
  Widget _buildCardActions({
    required BuildContext context,
    required EditScope scope,
    required VoidCallback onEdit,
    required VoidCallback onSave,
    required VoidCallback onDiscard,
    Widget? leadingAction,
  }) {
    return Obx(() {
      final currentScope = controller.editScope.value;
      if (currentScope == EditScope.none) {
        final canEdit = controller.canEditScope(scope);
        if (!canEdit && leadingAction == null) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: Row(
            mainAxisAlignment: leadingAction != null
                ? MainAxisAlignment.spaceBetween
                : MainAxisAlignment.end,
            children: [
              ?leadingAction,
              if (canEdit)
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Edit Permissions',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white70),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
            ],
          ),
        );
      } else if (currentScope == scope) {
        return Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onDiscard,
                icon: const Icon(Icons.close, size: 16, color: Colors.white),
                label: const Text(
                  'Discard',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: onSave,
                icon: const Icon(Icons.check, size: 16, color: Colors.black87),
                label: const Text(
                  'Save Changes',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ],
          ),
        );
      }
      return const SizedBox.shrink();
    });
  }

  /// Shared white-on-transparent status badge used in all profile cards.
  Widget _buildWhiteStatusBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  // ─── Helpers & Placeholders ──────────────────────────────────────────────

  Widget _buildEmptyState(BuildContext context) {
    return const AppStateView(
      type: AppStateViewType.noData,
      title: 'No permissions found',
      subtitle: 'Try a different search or filter.',
    );
  }

  Widget _buildNoSelectionPlaceholder(
    BuildContext context, {
    required IconData icon,
    required String message,
    required String description,
  }) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      hasShadow: false,
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppColors.disabledForeground(context)),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.onSurfaceVariant(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.disabledForeground(context),
            ),
          ),
        ],
      ),
    );
  }

  Map<VedxModule, List<Permission>> _getFilteredGroupedPermissions({
    required PermissionCategory category,
    required String query,
    required List<VedxModule> selectedModules,
  }) {
    final Map<VedxModule, List<Permission>> grouped = {};
    for (final p in Permission.values) {
      if (!p.isValidForCategory(category)) continue;

      if (query.isNotEmpty &&
          !p.label.toLowerCase().contains(query) &&
          !p.description.toLowerCase().contains(query) &&
          !p.module.label.toLowerCase().contains(query)) {
        continue;
      }

      if (selectedModules.isNotEmpty && !selectedModules.contains(p.module)) {
        continue;
      }

      grouped.putIfAbsent(p.module, () => []).add(p);
    }
    return grouped;
  }

  // ─── Search & Filter Bar ─────────────────────────────────────────────────

  Widget _buildLocalSearchAndFilter(
    BuildContext context,
    TextEditingController textController,
  ) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 40,
            child: TextField(
              controller: textController,
              onChanged: (val) => controller.searchQuery.value = val,
              decoration: InputDecoration(
                hintText: 'Search permissions...',
                prefixIcon: const Icon(Icons.search, size: 18),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: textController,
                  builder: (context, value, child) {
                    if (value.text.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.clear, size: 16),
                      onPressed: () {
                        textController.clear();
                        controller.searchQuery.value = '';
                      },
                    );
                  },
                ),
                filled: true,
                fillColor: AppColors.surface(context),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Obx(
          () => AppDropdown<VedxModule>(
            label: 'Modules',
            labelBuilder: (module) => module.label,
            descriptionBuilder: (module) => module.description,
            leadingBuilder: (module) => module.icon,
            items: Permission.values.map((p) => p.module).toSet().toList()
              ..sort((a, b) => a.label.compareTo(b.label)),
            isMultiSelect: true,
            isFilterChip: true,
            initialValue: controller.selectedModules.toList(),
            onChanged: (modules) {
              if (modules is List) {
                controller.selectedModules.assignAll(
                  modules.cast<VedxModule>(),
                );
              } else {
                controller.selectedModules.clear();
              }
            },
          ),
        ),
      ],
    );
  }
}
