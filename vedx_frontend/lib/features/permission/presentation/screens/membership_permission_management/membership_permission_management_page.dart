import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/shared/enums/vedx_module_enum.dart';
import 'package:vedx_frontend/features/membership/data/enums/membership_status.dart';
import 'package:vedx_frontend/features/membership/data/models/membership_mini_model.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/membership_permission_management/membership_permission_management_controller.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/permission_management_controller.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/widgets/permission_change_item.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/widgets/permission_module_group.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/widgets/permission_profile_card.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/divider.dart';
import 'package:vedx_frontend/shared/components/dropdown.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/bottom_sheet.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';

const _kMembershipGradient = [Color(0xFFC2185B), Color(0xFFEC407A)];
const _kMembershipShadow = Color(0xFFC2185B);

class MembershipPermissionManagementPage extends StatefulWidget {
  const MembershipPermissionManagementPage({super.key});

  @override
  State<MembershipPermissionManagementPage> createState() =>
      _MembershipPermissionManagementPageState();
}

class _MembershipPermissionManagementPageState
    extends State<MembershipPermissionManagementPage> {
  late final MembershipPermissionManagementController controller;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = Get.find<MembershipPermissionManagementController>();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  Future<void> _confirmAndSave() async {
    final changes = controller.getChangesForScope(EditScope.membership);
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

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Membership Permissions'),
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.activeMembership.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final m = controller.activeMembership.value;

        return RefreshIndicator(
          onRefresh: () => controller.loadMembershipPermissions(),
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
                _buildLocalSearchAndFilter(context),
                const SizedBox(height: AppSpacing.xl),
                ..._buildPermissionsList(context),
              ] else ...[
                _buildNoSelectionPlaceholder(
                  context,
                  icon: Icons.badge_outlined,
                  message: 'No membership selected',
                  description:
                      'Select a membership to begin customizing individual permissions.',
                ),
                const SizedBox(height: 16),
                if (controller.canEditMemberships)
                  Center(
                    child: AppDropdown<MembershipMiniModel>(
                      label: 'Select Membership',
                      paginatedFetcher: controller.fetchMemberships,
                      labelBuilder: (membership) => membership.name,
                      descriptionBuilder: (membership) => 'Code: ${membership.code}',
                      leadingBuilder: (membership) => membership.avatarUrl,
                      initialValue: null,
                      onChanged: (membership) {
                        if (membership != null) {
                          controller.selectActiveMembership(membership);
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
                                  source: item.avatarUrl,
                                  fallback: item.name,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AppText.labelLarge(
                                        item.name,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.w600,
                                        fontSize: 14,
                                        overflow: TextOverflow.ellipsis,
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
                      customTriggerBuilder:
                          (context, selected, errorText, openBottomSheet) {
                            return FilledButton.icon(
                              onPressed: openBottomSheet,
                              icon: const Icon(Icons.add),
                              label: const Text('Select Membership'),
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
      }),
    );
  }

  Widget _buildMembershipCard(BuildContext context, MembershipMiniModel m) {
    final canEdit = controller.canEditMemberships;
    final isEditing = controller.editScope.value != EditScope.none;
    final hasOverride =
        controller.membershipState.originalAllowed.isNotEmpty &&
        controller.membershipState.originalAllowed.values.any((val) => val);

    return PermissionProfileCard(
      gradientColors: _kMembershipGradient,
      shadowColor: _kMembershipShadow,
      avatar: AppAvatar(
        source: m.avatarUrl,
        fallback: m.name,
        size: AppAvatarSize.md,
      ),
      detailsColumn: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            m.name,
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
            'Code: ${m.code}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
            ),
          ),
        ],
      ),
      statusBadge: m.status != MembershipStatus.active
          ? _buildWhiteStatusBadge(m.status.label)
          : const SizedBox.shrink(),
      trailingAction: AppDropdown<MembershipMiniModel>(
        label: 'Select Membership',
        paginatedFetcher: controller.fetchMemberships,
        labelBuilder: (membership) => membership.name,
        descriptionBuilder: (membership) => 'Code: ${membership.code}',
        leadingBuilder: (membership) => membership.avatarUrl,
        initialValue: controller.activeMembership.value,
        enabled: !isEditing,
        onChanged: (membership) {
          if (membership != null) {
            controller.selectActiveMembership(membership);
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
                        AppText.labelLarge(
                          item.name,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w600,
                          fontSize: 14,
                          overflow: TextOverflow.ellipsis,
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
        onEdit: () => controller.startEditing(EditScope.membership),
        onSave: () => _confirmAndSave(),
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
                        'Are you sure you want to reset custom overrides for this membership? This will restore permissions to default role configuration.',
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
                    controller.deleteMembershipOverride(m.id);
                  }
                },
              )
            : null,
      ),
    );
  }

  List<Widget> _buildPermissionsList(BuildContext context) {
    final query = controller.searchQuery.value.toLowerCase();
    final selectedModules = controller.selectedModules;

    final Map<VedxModule, List<Permission>> grouped = {};
    for (final p in Permission.values) {
      if (!p.isValidForCategory(PermissionCategory.membership)) continue;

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

    if (grouped.isEmpty) {
      return [_buildEmptyState(context)];
    }

    final sortedModules = grouped.keys.toList()
      ..sort((a, b) => a.label.compareTo(b.label));

    final readOnly =
        !controller.canEditMemberships ||
        controller.editScope.value != EditScope.membership;

    return sortedModules.map((module) {
      final permissions = grouped[module]!;
      return PermissionModuleGroup(
        controller: controller,
        module: module,
        permissions: permissions,
        readOnly: readOnly,
        category: PermissionCategory.membership,
        scope: EditScope.membership,
      );
    }).toList();
  }

  Widget _buildCardActions({
    required BuildContext context,
    required VoidCallback onEdit,
    required VoidCallback onSave,
    required VoidCallback onDiscard,
    Widget? leadingAction,
  }) {
    return Obx(() {
      final currentScope = controller.editScope.value;
      if (currentScope == EditScope.none) {
        final canEdit = controller.canEditMemberships;
        if (!canEdit && leadingAction == null) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: Row(
            mainAxisAlignment: leadingAction != null
                ? MainAxisAlignment.spaceBetween
                : MainAxisAlignment.end,
            children: [
              if (leadingAction case final Widget action) action,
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
      } else {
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
    });
  }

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

  Widget _buildLocalSearchAndFilter(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 40,
            child: TextField(
              controller: _searchController,
              onChanged: (val) => controller.searchQuery.value = val,
              decoration: InputDecoration(
                hintText: 'Search permissions...',
                prefixIcon: const Icon(Icons.search, size: 18),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, child) {
                    if (value.text.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.clear, size: 16),
                      onPressed: () {
                        _searchController.clear();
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
