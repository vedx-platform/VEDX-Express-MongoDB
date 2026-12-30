import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/shadow.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/gradients.dart';
import 'package:vedx_frontend/shared/enums/vedx_module_enum.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/role/data/enums/membership_role.dart';
import 'package:vedx_frontend/features/role/data/models/role_full_model.dart';
import 'package:vedx_frontend/features/role/presentation/role_detail/role_detail_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/tab_bar.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/popup.dart';
import 'package:vedx_frontend/shared/utils/date_utils.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';
import 'package:vedx_frontend/shared/widgets/info_tile.dart';

class RoleDetailsPage extends GetView<RoleDetailsController> {
  const RoleDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Role Details', actions: []),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final role = controller.role.value;
        if (role == null) {
          return const Center(
            child: AppStateView(
              type: AppStateViewType.noData,
              title: 'Role Not Found',
              subtitle: 'The requested role profile could not be found.',
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadDetails(),
          child: NestedScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [SliverToBoxAdapter(child: _premiumHeader(context, role))];
            },
            body: AppTabBar(
              tabTitles: const ['Overview', 'Permissions', 'Audit'],
              icons: const [
                Icons.info_outline,
                Icons.vpn_key_outlined,
                Icons.history_toggle_off_outlined,
              ],

              tabContent: [
                SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: _overviewTab(context, role),
                ),
                SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: _permissionsTab(context, role),
                ),
                SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: _auditTab(context, role),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  /* ═══════════════════════════════════════════════════════
     PREMIUM HEADER
  ═══════════════════════════════════════════════════════ */
  Widget _premiumHeader(BuildContext context, RoleFullModel role) {
    final category = role.category;
    const double coverHeight = 120.0;
    const double avatarDiameter = 72.0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Solid/gradient banner background
            Container(
              height: coverHeight,
              width: double.infinity,
              decoration: BoxDecoration(gradient: AppGradients.cosmicPop),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: AppSpacing.lg,
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                bottom: AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: controller.goToEdit,
                        icon: Icon(
                          Icons.edit,
                          color: AppColors.primary(context),
                        ),
                      ),
                      SizedBox(width: AppSpacing.lg),
                      _adminActionButton(context, role),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: AppText.headlineSmall(
                          role.name,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AppChip(
                        label: category.label,
                        color: category.color,
                        leading: category.icon,
                        size: AppChipSize.small,
                        isPill: false,
                      ),
                      if (category == MembershipRole.organizationAdmin ||
                          category == MembershipRole.campusAdmin) ...[
                        Icon(Icons.circle, size: 6),
                        AppText.bodySmall(
                          'Administrator',
                          color: AppColors.error(context),
                          fontWeight: FontWeight.bold,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        Positioned(
          top: coverHeight - (avatarDiameter / 2),
          left: AppSpacing.lg,
          child: Container(
            width: avatarDiameter,
            height: avatarDiameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface(context),
              border: Border.all(color: AppColors.surface(context), width: 3),
              boxShadow: AppShadows.sm,
            ),
            child: CircleAvatar(
              backgroundColor: category.color.withValues(alpha: 0.1),
              child: Icon(
                category.icon,
                color: category.color,
                size: AppIconSize.lg,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _adminActionButton(BuildContext context, RoleFullModel role) {
    return AppPopup<String>(
      offset: const Offset(0, 40),
      onSelected: (value) {
        switch (value) {
          case 'delete':
            controller.delete(context);
            break;
        }
      },
      itemBuilder: (context) => [
        AppPopupMenuItem(
          value: 'delete',
          label: 'Delete Role',
          icon: Icons.delete_outline,
          isDestructive: true,
        ),
      ],
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHighest(context),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.more_horiz,
          color: AppColors.onSurfaceVariant(context),
          size: AppIconSize.sm,
        ),
      ),
    );
  }

  /* ═══════════════════════════════════════════════════════
     TAB 0 – OVERVIEW
  ═══════════════════════════════════════════════════════ */
  Widget _overviewTab(BuildContext context, RoleFullModel role) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (role.description != null && role.description!.isNotEmpty) ...[
          AppCard(
            title: 'Description',
            leading: Icons.description_outlined,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: AppText.bodyMedium(role.description!),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        AppCard(
          title: 'Role Settings & Flags',
          leading: Icons.settings_outlined,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              AppInfoTile(
                label: 'Administrator Rights',
                value:
                    (role.category == MembershipRole.organizationAdmin ||
                        role.category == MembershipRole.campusAdmin)
                    ? 'Enabled'
                    : 'Disabled',
                leading: Icons.admin_panel_settings_outlined,
                color:
                    (role.category == MembershipRole.organizationAdmin ||
                        role.category == MembershipRole.campusAdmin)
                    ? AppColors.error(context)
                    : AppColors.onSurfaceVariant(context),
                margin: EdgeInsets.zero,
              ),
              const SizedBox(height: AppSpacing.md),
              AppInfoTile(
                label: 'Attendance Tracking',
                value: role.attendanceRequired ? 'Required' : 'Optional',
                leading: Icons.co_present_outlined,
                color: role.attendanceRequired
                    ? AppColors.primary(context)
                    : AppColors.onSurfaceVariant(context),
                margin: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /* ═══════════════════════════════════════════════════════
     TAB 1 – PERMISSIONS
  ═══════════════════════════════════════════════════════ */
  Widget _permissionsTab(BuildContext context, RoleFullModel role) {
    final permissions = Permission.fromString(role.permissions ?? "0");
    if (permissions.isEmpty) {
      return const AppStateView(
        type: AppStateViewType.noData,
        title: "No permissions enabled",
        subtitle: "This role does not have any permissions assigned to it.",
      );
    }

    // Group permissions by their VedxModule
    final grouped = <VedxModule, List<Permission>>{};
    for (final p in permissions) {
      grouped.putIfAbsent(p.module, () => []).add(p);
    }

    return Column(
      children: grouped.entries.map((entry) {
        final module = entry.key;
        final modulePermissions = entry.value;

        return AppCard(
          title: module.label,
          leading: module.icon,
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.bodySmall(
                module.description,
                color: AppColors.onSurfaceVariant(context),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: modulePermissions.map((perm) {
                  return Tooltip(
                    message: perm.description,
                    child: AppChip(
                      leading: perm.icon,
                      label: perm.label,
                      variant: AppChipVariant.soft,
                      color: AppColors.primary(context),
                      size: AppChipSize.small,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  /* ═══════════════════════════════════════════════════════
     TAB 2 – AUDIT LOG
  ═══════════════════════════════════════════════════════ */
  Widget _auditTab(BuildContext context, RoleFullModel role) {
    return Column(
      children: [
        if (role.createdBy != null) ...[
          AppCard(
            title: 'Created By',
            leading: Icons.create_new_folder_outlined,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                AppAvatar(source: role.createdBy!.name),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.labelLarge(role.createdBy!.name),
                      if (role.createdAt != null) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        AppText.labelSmall(
                          'Created on: ${AppDateUtils.formatWithTime(role.createdAt!)}',
                          color: AppColors.onSurfaceVariant(context),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (role.updatedBy != null) ...[
          AppCard(
            title: 'Last Updated By',
            leading: Icons.update_outlined,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                AppAvatar(source: role.updatedBy!.name),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.labelLarge(role.updatedBy!.name),
                      if (role.updatedAt != null) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        AppText.labelSmall(
                          'Updated on: ${AppDateUtils.formatWithTime(role.updatedAt!)}',
                          color: AppColors.onSurfaceVariant(context),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
