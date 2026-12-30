import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/academic_period/data/enums/academic_period_status.dart';
import 'package:vedx_frontend/features/academic_period/data/models/academic_period_model.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_list/academic_period_list_controller.dart';
import 'package:vedx_frontend/shared/components/bottom_sheet.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/utils/date_utils.dart';

class AcademicPeriodTile extends StatelessWidget {
  final AcademicPeriodModel period;
  final AcademicPeriodListController controller;

  const AcademicPeriodTile({
    super.key,
    required this.period,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      isTile: true,
      onTap: () => Get.toNamed(AppRoutes.academicPeriod.details(period.id)),
      leading: Icons.calendar_month,
      title: period.name,
      subtitle: Row(
        children: [
          Icon(
            Icons.date_range,
            size: 14,
            color: AppColors.onSurfaceVariant(context),
          ),
          const SizedBox(width: AppSpacing.xs),
          AppText.bodySmall(
            '${AppDateUtils.formatDate(period.startDate)} - ${AppDateUtils.formatDate(period.endDate)}',
            color: AppColors.onSurfaceVariant(context),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppChip(
            label: period.status.label,
            color: period.status.color,
            isPill: true,
            size: AppChipSize.small,
          ),
          const SizedBox(width: AppSpacing.xs),
          _buildActionsMenu(context),
        ],
      ),
    );
  }

  Widget _buildActionsMenu(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _showActions(context),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh(context),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.more_vert,
          color: AppColors.onSurfaceVariant(context),
          size: 18,
        ),
      ),
    );
  }

  void _showActions(BuildContext context) {
    AppBottomSheet.show(
      context: context,
      title: period.name,
      showCloseButton: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(
              Icons.info_outline,
              color: AppColors.onSurfaceVariant(context),
            ),
            title: const AppText.bodyMedium('View Details'),
            onTap: () {
              Navigator.of(context).pop();
              Get.toNamed(AppRoutes.academicPeriod.details(period.id));
            },
          ),
          ListTile(
            leading: Icon(
              Icons.edit_outlined,
              color: AppColors.onSurfaceVariant(context),
            ),
            title: const AppText.bodyMedium('Edit Period'),
            onTap: () {
              Navigator.of(context).pop();
              Get.toNamed(AppRoutes.academicPeriod.edit(period.id));
            },
          ),
          if (period.status != AcademicPeriodStatus.active)
            ListTile(
              leading: Icon(
                Icons.play_circle_outline,
                color: AppColors.success(context),
              ),
              title: const AppText.bodyMedium('Set as Active Period'),
              onTap: () {
                Navigator.of(context).pop();
                controller.changeStatus(
                  context,
                  period.id,
                  AcademicPeriodStatus.active,
                );
              },
            ),
          if (period.status != AcademicPeriodStatus.completed)
            ListTile(
              leading: Icon(
                Icons.check_circle_outline,
                color: AppColors.warning(context),
              ),
              title: const AppText.bodyMedium('Mark as Completed'),
              onTap: () {
                Navigator.of(context).pop();
                controller.changeStatus(
                  context,
                  period.id,
                  AcademicPeriodStatus.completed,
                );
              },
            ),
          if (period.status != AcademicPeriodStatus.upcoming)
            ListTile(
              leading: Icon(Icons.schedule, color: AppColors.info(context)),
              title: const AppText.bodyMedium('Set as Upcoming'),
              onTap: () {
                Navigator.of(context).pop();
                controller.changeStatus(
                  context,
                  period.id,
                  AcademicPeriodStatus.upcoming,
                );
              },
            ),
          const Divider(),
          ListTile(
            leading: Icon(
              Icons.delete_outline,
              color: AppColors.error(context),
            ),
            title: AppText.bodyMedium(
              'Delete',
              color: AppColors.error(context),
            ),
            onTap: () {
              Navigator.of(context).pop();
              controller.delete(context, period.id);
            },
          ),
        ],
      ),
    );
  }
}
