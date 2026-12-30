import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_full_model.dart';
import 'package:vedx_frontend/features/campus/domain/repositories/i_campus_repository.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/utils/url_launcher_utils.dart';

class CampusDetailsController extends GetxController {
  final String id;

  CampusDetailsController({required this.id});

  final RxBool isLoading = true.obs;
  final Rxn<CampusFullModel> campus = Rxn<CampusFullModel>();
  final RxInt selectedTabIndex = 0.obs;

  final ICampusRepository _repo = Get.find<ICampusRepository>();

  @override
  void onInit() {
    super.onInit();
    loadDetails();
  }

  void setTabIndex(int index) => selectedTabIndex.value = index;

  /* ─── Interactive actions ─────────────────────────────────────────────── */
  void callPhone(String? phone) => UrlLauncherUtils.launchPhone(phone);
  void sendEmail(String? email) => UrlLauncherUtils.launchEmail(email);
  void openWebsite(String? url) => UrlLauncherUtils.launchBrowser(url);
  void openMaps(String? url) => UrlLauncherUtils.launchBrowser(url);

  /* ─── Load ────────────────────────────────────────────────────────────── */
  Future<void> loadDetails() async {
    isLoading.value = true;
    try {
      final model = await _repo.getById(id);
      if (model == null) {
        AppSnackBar.showError('Campus not found.');
        isLoading.value = false;
        return;
      }
      campus.value = model;
    } catch (e) {
      AppSnackBar.showError('Failed to load campus: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /* ─── Navigation ──────────────────────────────────────────────────────── */
  void goToEdit() => Get.toNamed(AppRoutes.campus.edit(id));

  /* ─── Administrative actions ─────────────────────────────────────────────── */
  Future<void> setPrimary(BuildContext context) async {
    final confirmed = await AppDialog.showConfirm(
      context: context,
      title: "Set Primary Campus",
      content:
          "Are you sure you want to set this campus as the primary campus for this organization?",
      confirmText: "Set Primary",
    );

    if (confirmed != true) return;

    try {
      final res = await _repo.setPrimaryCampus(id);
      if (res.success) {
        AppSnackBar.showSuccess("Primary campus set successfully");
        loadDetails();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to set primary campus");
    }
  }

  Future<void> delete(BuildContext context) async {
    final confirmed = await AppDialog.showDelete(
      context: context,
      title: "Delete Campus",
      content:
          "Are you sure you want to delete this campus? This action is irreversible.",
      confirmText: "Delete",
    );

    if (confirmed != true) return;

    try {
      final res = await _repo.delete(id);
      if (res.success) {
        AppSnackBar.showSuccess("Campus deleted successfully");
        Get.back();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to delete campus");
    }
  }
}
