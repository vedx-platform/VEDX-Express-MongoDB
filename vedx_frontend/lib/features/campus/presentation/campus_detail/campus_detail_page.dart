import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/shadow.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/campus/data/enums/campus_facility.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_full_model.dart';
import 'package:vedx_frontend/features/campus/presentation/campus_detail/campus_detail_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/popup.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/tab_bar.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/utils/date_utils.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';
import 'package:vedx_frontend/shared/widgets/info_tile.dart';

class CampusDetailsPage extends GetView<CampusDetailsController> {
  const CampusDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Campus Profile', actions: []),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final campus = controller.campus.value;
        if (campus == null) {
          return const Center(
            child: AppStateView(
              type: AppStateViewType.noData,
              title: 'Campus Not Found',
              subtitle: 'The requested campus profile could not be found.',
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadDetails(),
          child: NestedScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(child: _premiumHeader(context, campus)),
              ];
            },
            body: AppTabBar(
              tabTitles: const ['Overview', 'Schedule'],
              icons: const [Icons.info_outline, Icons.schedule_outlined],
              tabContent: [
                SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: _overviewTab(context, campus),
                ),
                SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: _scheduleTab(context, campus),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  /* ═══════════════════════════════════════════════════════
     PREMIUM BANNER HEADER
  ═══════════════════════════════════════════════════════ */
  Widget _premiumHeader(BuildContext context, CampusFullModel campus) {
    final coverUrl = campus.imageUrls.isNotEmpty
        ? campus.imageUrls.first
        : 'https://images.unsplash.com/photo-1541339907198-e08756dedf3f?q=80&w=800';

    const double coverHeight = 160.0;
    const double avatarDiameter = 88.0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: AppSpacing.lg,
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                bottom: AppSpacing.lg,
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
                      _adminActionButton(context, campus),
                    ],
                  ),

                  Row(
                    children: [
                      Expanded(
                        child: AppText.headlineSmall(
                          campus.name,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (campus.isPrimary) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Tooltip(
                          message: 'Primary Campus',
                          child: Icon(
                            Icons.star,
                            color: AppColors.warning(context),
                            size: AppIconSize.sm,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (campus.organization != null) ...[
                    AppText.bodyMedium(
                      campus.organization!.name,
                      color: AppColors.onSurfaceVariant(context),
                      fontWeight: FontWeight.w500,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AppText.bodySmall(
                        campus.code,
                        color: AppColors.primary(context),
                        fontWeight: FontWeight.bold,
                      ),
                      if (campus.establishedAt != null) ...[
                        Icon(Icons.circle, size: 6),
                        AppText.bodySmall(
                          'Est. ${AppDateUtils.formatDate(campus.establishedAt!)}',
                          color: AppColors.onSurfaceVariant(context),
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
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surface(context), width: 4),
              boxShadow: AppShadows.md,
            ),
            child: AppAvatar(
              source: campus.logoUrl,
              fallback: campus.name,
              size: AppAvatarSize.xl,
              enableFullScreen: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _adminActionButton(BuildContext context, CampusFullModel campus) {
    return AppPopup<String>(
      offset: const Offset(0, 40),
      onSelected: (value) {
        switch (value) {
          case 'primary':
            controller.setPrimary(context);
            break;
          case 'delete':
            controller.delete(context);
            break;
        }
      },
      itemBuilder: (context) {
        return [
          if (!campus.isPrimary)
            AppPopupMenuItem(
              value: 'primary',
              label: 'Set Primary',
              icon: Icons.star,
            ),
          const PopupMenuDivider(),
          AppPopupMenuItem(
            value: 'delete',
            label: 'Delete Campus',
            icon: Icons.delete_outline,
            isDestructive: true,
          ),
        ];
      },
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
  Widget _overviewTab(BuildContext context, CampusFullModel campus) {
    final address = campus.address;

    final List<Widget> regRows = [];
    final List<AppInfoTile> regTiles = [
      AppInfoTile(
        label: 'Campus Code',
        value: campus.code,
        leading: Icons.qr_code_outlined,
        margin: EdgeInsets.zero,
      ),
      AppInfoTile(
        label: 'Status',
        value: campus.status.label.toUpperCase(),
        leading: campus.status.icon,
        color: campus.status.color,
        margin: EdgeInsets.zero,
      ),
    ];

    if (campus.establishedAt != null) {
      regTiles.add(
        AppInfoTile(
          label: 'Established',
          value: AppDateUtils.formatDate(campus.establishedAt!),
          leading: Icons.calendar_today_outlined,
          margin: EdgeInsets.zero,
        ),
      );
    }

    for (int i = 0; i < regTiles.length; i += 2) {
      if (i + 1 < regTiles.length) {
        regRows.add(
          Padding(
            padding: EdgeInsets.only(top: i > 0 ? AppSpacing.md : 0),
            child: Row(
              children: [
                Expanded(child: regTiles[i]),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: regTiles[i + 1]),
              ],
            ),
          ),
        );
      } else {
        regRows.add(
          Padding(
            padding: EdgeInsets.only(top: i > 0 ? AppSpacing.md : 0),
            child: Row(children: [Expanded(child: regTiles[i])]),
          ),
        );
      }
    }

    // Facilities chip rendering
    final facilitiesList = campus.facilities
        .map((f) => CampusFacility.fromValue(f))
        .whereType<CampusFacility>()
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Registration Details ──
        _infoSection(
          context,
          title: 'Campus registration',
          icon: Icons.assignment_outlined,
          children: regRows,
        ),
        const SizedBox(height: AppSpacing.lg),

        // ── Address Card ──
        if (address != null) ...[
          _infoSection(
            context,
            title: 'Location / Address',
            icon: Icons.location_on_outlined,
            children: [
              AppInfoTile(
                label: 'Street Address',
                value: address.line ?? '',
                leading: Icons.navigation_outlined,
                margin: EdgeInsets.zero,
              ),
              if (address.landmark != null && address.landmark!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                AppInfoTile(
                  label: 'Landmark',
                  value: address.landmark!,
                  leading: Icons.pin_drop_outlined,
                  margin: EdgeInsets.zero,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppInfoTile(
                      label: 'City',
                      value: address.city ?? '—',
                      leading: Icons.location_city_outlined,
                      margin: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppInfoTile(
                      label: 'Pincode',
                      value: address.pincode ?? '—',
                      leading: Icons.pin_outlined,
                      margin: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppInfoTile(
                      label: 'District',
                      value: address.district?.label ?? '—',
                      leading: Icons.map_outlined,
                      margin: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppInfoTile(
                      label: 'State',
                      value: address.state?.label ?? '—',
                      leading: Icons.map_outlined,
                      margin: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ],

        // ── Facilities Section ──
        if (facilitiesList.isNotEmpty) ...[
          AppCard(
            title: 'Campus Infrastructure & Facilities',
            leading: Icons.domain_outlined,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: facilitiesList.map((facility) {
                return AppChip(
                  label: facility.label,
                  leading: facility.icon,
                  color: AppColors.primary(context),
                  variant: AppChipVariant.soft,
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  /* ═══════════════════════════════════════════════════════
     TAB 2 – SCHEDULE
  ═══════════════════════════════════════════════════════ */
  Widget _scheduleTab(BuildContext context, CampusFullModel campus) {
    final schedule = campus.schedule;
    if (schedule == null) {
      return const AppStateView(
        type: AppStateViewType.noData,
        title: 'Schedule Configuration Empty',
        subtitle: 'No schedule parameters configured yet.',
      );
    }

    return Column(
      children: [
        AppCard(
          title: 'Timing & Shifts',
          leading: Icons.schedule_outlined,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppInfoTile(
                      label: 'Start Time',
                      value: schedule.startTime ?? '—',
                      leading: Icons.login_outlined,
                      margin: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppInfoTile(
                      label: 'End Time',
                      value: schedule.endTime ?? '—',
                      leading: Icons.logout_outlined,
                      margin: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: schedule.hasAssembly
                            ? AppColors.successLight.withValues(alpha: 0.1)
                            : AppColors.surfaceContainerHighest(context),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            schedule.hasAssembly
                                ? Icons.check_circle
                                : Icons.cancel,
                            color: schedule.hasAssembly
                                ? AppColors.success(context)
                                : AppColors.disabledForeground(context),
                          ),
                          const SizedBox(width: 8),
                          AppText.bodyMedium(
                            'Daily Assembly',
                            fontWeight: FontWeight.bold,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: schedule.isShiftBased
                            ? AppColors.primary(context).withValues(alpha: 0.1)
                            : AppColors.surfaceContainerHighest(context),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            schedule.isShiftBased
                                ? Icons.check_circle
                                : Icons.cancel,
                            color: schedule.isShiftBased
                                ? AppColors.primary(context)
                                : AppColors.disabledForeground(context),
                          ),
                          const SizedBox(width: 8),
                          AppText.bodyMedium(
                            'Shift Operations',
                            fontWeight: FontWeight.bold,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        if (schedule.workingDays.isNotEmpty)
          AppCard(
            title: 'Working Days',
            leading: Icons.calendar_month_outlined,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: schedule.workingDays.map((day) {
                return AppChip(
                  label: day.label,
                  color: AppColors.primary(context),
                  variant: AppChipVariant.soft,
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  /* ═══════════════════════════════════════════════════════
     HELEPERS
  ═══════════════════════════════════════════════════════ */

  Widget _infoSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return AppCard(
      title: title,
      leading: icon,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
