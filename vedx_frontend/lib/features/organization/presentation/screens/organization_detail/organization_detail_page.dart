import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/campus/data/enums/campus_status.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_list_model.dart';
import 'package:vedx_frontend/features/organization/data/enums/organization_status.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_full_model.dart';
import 'package:vedx_frontend/features/organization/presentation/screens/organization_detail/organization_detail_controller.dart';
import 'package:vedx_frontend/features/role/data/models/role_list_model.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/tab_bar.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/utils/date_utils.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';
import 'package:vedx_frontend/shared/widgets/info_tile.dart';

class OrganizationDetailsPage extends GetView<OrganizationDetailsController> {
  const OrganizationDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Organization Profile'),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final org = controller.organization.value;
        if (org == null) {
          return const Center(
            child: AppStateView(
              type: AppStateViewType.noData,
              title: 'Organization Not Found',
              subtitle: 'The requested organization could not be found.',
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadDetails(),
          child: NestedScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [SliverToBoxAdapter(child: _premiumHeader(context, org))];
            },
            body: AppTabBar(
              tabTitles: const ['About', 'Campuses', 'Roles'],
              icons: const [
                Icons.info_outline_rounded,
                Icons.domain_rounded,
                Icons.badge_outlined,
              ],
              tabContent: [
                _AboutTabContent(org: org),
                const _CampusesTabContent(),
                const _RolesTabContent(),
              ],
            ),
          ),
        );
      }),
    );
  }

  /* -------------------------------------------------------
     PREMIUM LINKEDIN HEADER
  ------------------------------------------------------- */
  Widget _premiumHeader(BuildContext context, OrganizationFullModel org) {
    final coverUrls = org.coverImages.isNotEmpty == true
        ? org.coverImages.map((e) => e.url).whereType<String>().toList()
        : <String>[];
    final String coverUrl = coverUrls.isNotEmpty
        ? coverUrls.first
        : 'https://images.unsplash.com/photo-1541339907198-e08756dedf3f?q=80&w=800';
    final logoUrl = org.logoUrl;

    const double coverHeight = 160.0;
    const double avatarDiameter = 88.0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // -- Cover Photo Banner --
            Container(
              height: coverHeight,
              width: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(coverUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // -- Main Header Details Card --
            Container(
              color: AppColors.surface(context),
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
                      const SizedBox(width: AppSpacing.lg),
                      _adminActionButton(context, org),
                    ],
                  ),
                  // Name & Verification Badge
                  Row(
                    children: [
                      Expanded(
                        child: AppText.headlineSmall(
                          org.name,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (org.verified) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Icon(
                          Icons.verified,
                          color: AppColors.primary(context),
                          size: 20,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),

                  // Tagline / Subtitle
                  if (org.tagline != null && org.tagline!.isNotEmpty) ...[
                    AppText.labelMedium(
                      org.tagline!,
                      color: AppColors.onSurfaceVariant(context),
                      fontWeight: FontWeight.w500,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],

                  // Metadata list: Type · Established
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AppText.bodySmall(
                        org.type.label,
                        color: AppColors.primary(context),
                        fontWeight: FontWeight.bold,
                      ),
                      if (org.establishedAt != null) ...[
                        _dot(context),
                        AppText.labelMedium(
                          'Est. ${AppDateUtils.formatDate(org.establishedAt!)}',
                          color: AppColors.onSurfaceVariant(context),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ],
        ),

        // -- Overlapping Avatar (Positioned right bottom of banner) --
        Positioned(
          top: coverHeight - (avatarDiameter / 2),
          left: AppSpacing.lg,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surface(context), width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: AppAvatar(
              source: logoUrl,
              fallback: org.name,
              size: AppAvatarSize.xl,
              enableFullScreen: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _adminActionButton(BuildContext context, OrganizationFullModel org) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'verify':
            controller.verify(context, true);
            break;
          case 'unverify':
            controller.verify(context, false);
            break;
          case 'suspend':
            controller.suspend(context);
            break;
          case 'activate':
            controller.activate();
            break;
          case 'delete':
            controller.delete(context);
            break;
          case 'edit':
            controller.goToEdit();
            break;
        }
      },
      itemBuilder: (context) {
        return [
          PopupMenuItem(
            value: 'edit',
            child: ListTile(
              leading: Icon(
                Icons.edit_outlined,
                color: AppColors.primary(context),
              ),
              title: const AppText.bodyMedium('Edit Profile'),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const PopupMenuDivider(),
          if (!org.verified)
            PopupMenuItem(
              value: 'verify',
              child: ListTile(
                leading: Icon(
                  Icons.verified_user,
                  color: AppColors.success(context),
                ),
                title: const AppText.bodyMedium('Verify'),
                dense: true,
                contentPadding: EdgeInsets.zero,
              ),
            )
          else
            PopupMenuItem(
              value: 'unverify',
              child: ListTile(
                leading: Icon(
                  Icons.remove_moderator,
                  color: AppColors.warning(context),
                ),
                title: const AppText.bodyMedium('Unverify'),
                dense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          if (org.status == OrganizationStatus.active)
            PopupMenuItem(
              value: 'suspend',
              child: ListTile(
                leading: Icon(
                  Icons.pause_circle_outline,
                  color: AppColors.warning(context),
                ),
                title: const AppText.bodyMedium('Suspend'),
                dense: true,
                contentPadding: EdgeInsets.zero,
              ),
            )
          else if (org.status == OrganizationStatus.suspended)
            PopupMenuItem(
              value: 'activate',
              child: ListTile(
                leading: Icon(
                  Icons.play_circle_outline,
                  color: AppColors.success(context),
                ),
                title: const AppText.bodyMedium('Activate'),
                dense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          const PopupMenuDivider(),
          PopupMenuItem(
            value: 'delete',
            child: ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: AppColors.error(context),
              ),
              title: const AppText.bodyMedium('Delete'),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ];
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHighest(context),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.more_horiz,
          color: AppColors.onSurfaceVariant(context),
          size: 20,
        ),
      ),
    );
  }

  Widget _dot(BuildContext context) {
    return Container(
      width: 4,
      height: 4,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: AppColors.outline(context),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _AboutTabContent extends StatelessWidget {
  final OrganizationFullModel org;

  const _AboutTabContent({required this.org});

  @override
  Widget build(BuildContext context) {
    final estDate = org.establishedAt != null
        ? AppDateUtils.formatDate(org.establishedAt!)
        : 'Not specified';
    final createdByName = org.createdBy?.name ?? 'System';
    final createdAtVal = org.createdAt != null
        ? AppDateUtils.formatWithTime(org.createdAt!)
        : 'Not available';
    final updatedAtVal = org.updatedAt != null
        ? AppDateUtils.formatWithTime(org.updatedAt!)
        : 'Not available';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          // -- Basic Info Card --
          AppCard(
            title: 'Basic Information',
            leading: Icons.business_outlined,
            child: Column(
              children: [
                AppInfoTile(
                  leading: Icons.badge_outlined,
                  label: 'Organization Name',
                  value: org.name,
                ),
                AppInfoTile(
                  leading: Icons.qr_code_outlined,
                  label: 'Code',
                  value: org.code,
                  showCopyButton: true,
                ),
                AppInfoTile(
                  leading: org.type.icon,
                  label: 'Type',
                  value: org.type.label,
                  color: org.type.color,
                ),
                AppInfoTile(
                  leading: Icons.online_prediction_outlined,
                  label: 'Delivery Mode',
                  value: org.deliveryMode.label,
                ),
                AppInfoTile(
                  leading: Icons.calendar_today_outlined,
                  label: 'Established Date',
                  value: estDate,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // -- Verification & Status Card --
          AppCard(
            title: 'Status & Verification',
            leading: Icons.shield_outlined,
            child: Column(
              children: [
                AppInfoTile(
                  leading: Icons.traffic_outlined,
                  label: 'Account Status',
                  value: org.status.label.toUpperCase(),
                  color: org.status == OrganizationStatus.active
                      ? AppColors.success(context)
                      : AppColors.warning(context),
                ),
                AppInfoTile(
                  leading: Icons.verified_user_outlined,
                  label: 'Verification Status',
                  value: org.verified ? 'Verified' : 'Not Verified',
                  color: org.verified
                      ? AppColors.success(context)
                      : AppColors.error(context),
                  trailing: Icon(
                    org.verified ? Icons.verified : Icons.warning_amber_rounded,
                    color: org.verified
                        ? AppColors.success(context)
                        : AppColors.error(context),
                    size: 20,
                  ),
                ),
                if (org.verificationNotes != null &&
                    org.verificationNotes!.isNotEmpty)
                  AppInfoTile(
                    leading: Icons.notes_outlined,
                    label: 'Verification Notes',
                    value: org.verificationNotes!,
                    isHorizontal: false,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // -- Description Card --
          if (org.description != null && org.description!.isNotEmpty) ...[
            AppCard(
              title: 'About Organization',
              leading: Icons.info_outline_rounded,
              child: AppText.bodyMedium(
                org.description!,
                color: AppColors.onSurfaceVariant(context),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // -- System Info / Audit Card --
          AppCard(
            title: 'System Info',
            leading: Icons.history_outlined,
            child: Column(
              children: [
                AppInfoTile(
                  leading: Icons.person_outline,
                  label: 'Created By',
                  value: createdByName,
                ),
                AppInfoTile(
                  leading: Icons.access_time_outlined,
                  label: 'Created At',
                  value: createdAtVal,
                ),
                if (org.updatedBy != null)
                  AppInfoTile(
                    leading: Icons.person_outline,
                    label: 'Updated By',
                    value: org.updatedBy!.name,
                  ),
                AppInfoTile(
                  leading: Icons.update_outlined,
                  label: 'Last Updated',
                  value: updatedAtVal,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CampusesTabContent extends GetView<OrganizationDetailsController> {
  const _CampusesTabContent();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isCampusesLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final items = controller.campuses;
      if (items.isEmpty) {
        return const SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: AppStateView(
            type: AppStateViewType.noData,
            title: 'No Campuses Found',
            subtitle:
                'No campuses have been registered under this organization yet.',
          ),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: items.length,
        separatorBuilder: (context, index) =>
            const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final campus = items[index];
          return _CampusItemCard(campus: campus);
        },
      );
    });
  }
}

class _CampusItemCard extends StatelessWidget {
  final CampusListModel campus;

  const _CampusItemCard({required this.campus});

  @override
  Widget build(BuildContext context) {
    final locationText = [
      if (campus.city != null && campus.city!.isNotEmpty) campus.city,
      if (campus.state != null && campus.state!.isNotEmpty) campus.state,
    ].join(', ');

    return AppCard(
      onTap: () => Get.toNamed(AppRoutes.campus.details(campus.id)),
      title: Row(
        children: [
          Expanded(
            child: AppText.titleSmall(
              campus.name,
              fontWeight: FontWeight.bold,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppChip(
              label: campus.code,
              color: AppColors.primary(context),
              size: AppChipSize.small,
            ),
            campus.status != CampusStatus.active
                ? AppChip(
                    label: campus.status.label,
                    color: campus.status.color,
                    size: AppChipSize.small,
                    isPill: true,
                  )
                : SizedBox.shrink(),
            if (campus.isPrimary) ...[
              const SizedBox(width: AppSpacing.xs),
              AppChip(
                label: 'Primary',
                color: AppColors.warning(context),
                leading: Icons.star_rounded,
                size: AppChipSize.small,
              ),
            ],
          ],
        ),
      ),
      leading: AppAvatar(
        source: campus.logoUrl,
        fallback: campus.name,
        size: AppAvatarSize.md,
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: AppColors.onSurfaceVariant(context),
      ),
      child: locationText.isNotEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.xs),
                AppInfoTile(
                  leading: Icons.location_on_outlined,
                  label: 'Location',
                  value: locationText,
                  margin: EdgeInsets.zero,
                ),
              ],
            )
          : null,
    );
  }
}

class _RolesTabContent extends GetView<OrganizationDetailsController> {
  const _RolesTabContent();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isRolesLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final items = controller.roles;
      if (items.isEmpty) {
        return const SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: AppStateView(
            type: AppStateViewType.noData,
            title: 'No Roles Found',
            subtitle:
                'No membership roles have been defined for this organization yet.',
          ),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: items.length,
        separatorBuilder: (context, index) =>
            const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final role = items[index];
          return _RoleItemCard(role: role);
        },
      );
    });
  }
}

class _RoleItemCard extends StatelessWidget {
  final RoleListModel role;

  const _RoleItemCard({required this.role});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => Get.toNamed(AppRoutes.role.details(role.id)),
      title: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              AppText.titleSmall(
                role.name,
                fontWeight: FontWeight.bold,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  role.attendanceRequired
                      ? AppChip(
                          label: role.attendanceRequired
                              ? 'Attendance Required'
                              : 'Attendance Optional',
                          color: role.attendanceRequired
                              ? AppColors.warning(context)
                              : AppColors.success(context),
                          size: AppChipSize.small,
                        )
                      : SizedBox.shrink(),
                  const SizedBox(width: AppSpacing.sm),
                  AppChip(
                    label: role.category.label,
                    size: AppChipSize.small,
                    color: AppColors.primary(context),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      leading: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: role.category.color.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(
          role.category.icon,
          color: role.category.color,
          size: AppIconSize.md,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: AppColors.onSurfaceVariant(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (role.description != null && role.description!.isNotEmpty) ...[
            AppText.bodyMedium(
              role.description!,
              color: AppColors.onSurfaceVariant(context),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}
