import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_detail/academic_period_detail_controller.dart';
import 'package:vedx_frontend/features/academic_period/data/models/academic_period_model.dart';
import 'package:vedx_frontend/features/academic_period/data/enums/academic_period_status.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/popup.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';
import 'package:vedx_frontend/shared/widgets/info_tile.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';

class AcademicPeriodDetailsPage
    extends GetView<AcademicPeriodDetailsController> {
  const AcademicPeriodDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Academic Period Profile', actions: []),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final period = controller.academicPeriod.value;
        if (period == null) {
          return const Center(
            child: AppStateView(
              type: AppStateViewType.noData,
              title: 'Academic Period Not Found',
              subtitle:
                  'The requested academic period profile could not be found.',
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadDetails(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _headerCard(context, period),
                const SizedBox(height: AppSpacing.lg),
                _overviewCard(context, period),
                const SizedBox(height: AppSpacing.lg),
                _auditCard(context, period),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _headerCard(BuildContext context, AcademicPeriodModel period) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primary(context).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.calendar_today_outlined,
              color: AppColors.primary(context),
              size: 32,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.headlineSmall(period.name, fontWeight: FontWeight.bold),
                const SizedBox(height: AppSpacing.sm),
                AppChip(
                  label: period.status.label,
                  color: period.status.color,
                  isPill: true,
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: controller.goToEdit,
                icon: Icon(Icons.edit, color: AppColors.primary(context)),
              ),
              const SizedBox(width: AppSpacing.xs),
              _actionsMenu(context, period),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionsMenu(BuildContext context, AcademicPeriodModel period) {
    return AppPopup<String>(
      offset: const Offset(0, 40),
      onSelected: (value) {
        switch (value) {
          case 'activate':
            controller.changeStatus(context, AcademicPeriodStatus.active);
            break;
          case 'complete':
            controller.changeStatus(context, AcademicPeriodStatus.completed);
            break;
          case 'upcoming':
            controller.changeStatus(context, AcademicPeriodStatus.upcoming);
            break;
          case 'delete':
            controller.delete(context);
            break;
        }
      },
      itemBuilder: (context) {
        return [
          if (period.status != AcademicPeriodStatus.active)
            AppPopupMenuItem(
              value: 'activate',
              label: 'Set as Active Period',
              icon: Icons.play_circle_outline,
            ),
          if (period.status != AcademicPeriodStatus.completed)
            AppPopupMenuItem(
              value: 'complete',
              label: 'Mark as Completed',
              icon: Icons.check_circle_outline,
            ),
          if (period.status != AcademicPeriodStatus.upcoming)
            AppPopupMenuItem(
              value: 'upcoming',
              label: 'Set as Upcoming',
              icon: Icons.schedule,
            ),
          const PopupMenuDivider(),
          AppPopupMenuItem(
            value: 'delete',
            label: 'Delete Period',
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

  Widget _overviewCard(BuildContext context, AcademicPeriodModel period) {
    final dateFormat = DateFormat('MMMM dd, yyyy');

    return AppCard(
      title: 'Overview',
      leading: Icons.info_outline,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          if (period.organization != null) ...[
            AppInfoTile(
              label: 'Organization',
              value: period.organization!.name.isNotEmpty
                  ? period.organization!.name
                  : period.organization!.code,
              leading: Icons.business,
              margin: EdgeInsets.zero,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          Row(
            children: [
              Expanded(
                child: AppInfoTile(
                  label: 'Start Date',
                  value: dateFormat.format(period.startDate),
                  leading: Icons.login,
                  margin: EdgeInsets.zero,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppInfoTile(
                  label: 'End Date',
                  value: dateFormat.format(period.endDate),
                  leading: Icons.logout,
                  margin: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppInfoTile(
            label: 'Status Details',
            value: period.status.description,
            leading: period.status.icon,
            color: period.status.color,
            margin: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _auditCard(BuildContext context, AcademicPeriodModel period) {
    final timeFormat = DateFormat('MMM dd, yyyy - hh:mm a');

    return AppCard(
      title: 'Audit Information',
      leading: Icons.history,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          if (period.createdBy != null) ...[
            AppInfoTile(
              label: 'Created By',
              value: period.createdBy!.name.isNotEmpty
                  ? '${period.createdBy!.name} (${period.createdBy!.code})'
                  : period.createdBy!.id,
              leading: Icons.person_outline,
              margin: EdgeInsets.zero,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (period.createdAt != null) ...[
            AppInfoTile(
              label: 'Created At',
              value: timeFormat.format(period.createdAt!),
              leading: Icons.access_time,
              margin: EdgeInsets.zero,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (period.updatedBy != null) ...[
            AppInfoTile(
              label: 'Updated By',
              value: period.updatedBy!.name.isNotEmpty
                  ? '${period.updatedBy!.name} (${period.updatedBy!.code})'
                  : period.updatedBy!.id,
              leading: Icons.edit_attributes_outlined,
              margin: EdgeInsets.zero,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (period.updatedAt != null) ...[
            AppInfoTile(
              label: 'Last Updated At',
              value: timeFormat.format(period.updatedAt!),
              leading: Icons.update,
              margin: EdgeInsets.zero,
            ),
          ],
        ],
      ),
    );
  }
}
