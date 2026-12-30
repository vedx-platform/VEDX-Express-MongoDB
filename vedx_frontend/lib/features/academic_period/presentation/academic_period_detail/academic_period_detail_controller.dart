import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/academic_period/data/enums/academic_period_status.dart';
import 'package:vedx_frontend/features/academic_period/data/models/academic_period_model.dart';
import 'package:vedx_frontend/features/academic_period/domain/repositories/i_academic_period_repository.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

class AcademicPeriodDetailsController extends GetxController {
  final String id;

  AcademicPeriodDetailsController({required this.id});

  final IAcademicPeriodRepository _repo = Get.find<IAcademicPeriodRepository>();

  final Rxn<AcademicPeriodModel> academicPeriod = Rxn<AcademicPeriodModel>();
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadDetails();
  }

  Future<void> loadDetails() async {
    isLoading.value = true;
    try {
      final model = await _repo.getById(id);
      if (model != null) {
        academicPeriod.value = model;
      } else {
        AppSnackBar.showError('Academic period not found.');
        Get.back();
      }
    } catch (e) {
      AppSnackBar.showError('Failed to load academic period details: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void goToEdit() {
    Get.toNamed(AppRoutes.academicPeriod.edit(id))?.then((_) => loadDetails());
  }

  Future<void> changeStatus(
    BuildContext context,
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
          ? "Are you sure you want to activate this academic period? Any previously active academic period in this organization must be completed first."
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
        loadDetails();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to update academic period status");
    }
  }

  Future<void> delete(BuildContext context) async {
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
        Get.back();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to delete academic period");
    }
  }
}
