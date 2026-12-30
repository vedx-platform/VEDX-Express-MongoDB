import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/core/pagination/pagination_controller.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/academic_period/data/enums/academic_period_status.dart';
import 'package:vedx_frontend/features/academic_period/data/models/academic_period_model.dart';
import 'package:vedx_frontend/features/academic_period/domain/repositories/i_academic_period_repository.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

class AcademicPeriodListController extends GetxController {
  final IAcademicPeriodRepository _repo = Get.find<IAcademicPeriodRepository>();

  late final PaginationController<AcademicPeriodModel> pagination;

  @override
  void onInit() {
    super.onInit();

    final organizationId = AuthStorage.activeOrganizationId ?? '';

    pagination = PaginationController<AcademicPeriodModel>(
      fetch: ({cursor, search, filters, sortOrder}) {
        return _repo.list(
          queryParameters: {
            'cursor': cursor,
            'search': search,
            'organizationId': organizationId,
            ...?filters,
          },
        );
      },
    );
  }

  Future<void> changeStatus(
    BuildContext context,
    String id,
    AcademicPeriodStatus newStatus,
  ) async {
    final actionName = newStatus == AcademicPeriodStatus.active
        ? 'Activate'
        : (newStatus == AcademicPeriodStatus.completed
              ? 'Complete'
              : 'Set to Upcoming');

    final confirmed = await AppDialog.showConfirm(
      context: context,
      title: "$actionName Academic Period",
      content: newStatus == AcademicPeriodStatus.active
          ? "Are you sure you want to activate this academic period? Any other currently active period in this organization must be completed first."
          : "Are you sure you want to change status to ${newStatus.label}?",
      confirmText: actionName,
    );

    if (confirmed != true) return;

    try {
      final res = await _repo.updateStatus(id, newStatus);
      if (res.success) {
        AppSnackBar.showSuccess(
          "Academic period status updated to ${newStatus.label}",
        );
        pagination.loadInitial();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to update academic period status");
    }
  }

  Future<void> delete(BuildContext context, String id) async {
    final confirmed = await AppDialog.showDelete(
      context: context,
      title: "Delete Academic Period",
      content:
          "Are you sure you want to delete this academic period? This action is irreversible.",
      confirmText: "Delete",
    );

    if (confirmed != true) return;

    try {
      final res = await _repo.delete(id);
      if (res.success) {
        AppSnackBar.showSuccess("Academic period deleted successfully");
        pagination.loadInitial();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to delete academic period");
    }
  }

  @override
  void onClose() {
    pagination.dispose();
    super.onClose();
  }
}
