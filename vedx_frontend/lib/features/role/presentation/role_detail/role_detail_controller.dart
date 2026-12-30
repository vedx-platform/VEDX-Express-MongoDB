import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/role/data/models/role_full_model.dart';
import 'package:vedx_frontend/features/role/domain/repositories/i_role_repository.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

class RoleDetailsController extends GetxController {
  final String id;

  RoleDetailsController({required this.id});

  final RxBool isLoading = true.obs;
  final Rxn<RoleFullModel> role = Rxn<RoleFullModel>();
  final RxInt selectedTabIndex = 0.obs;

  final IRoleRepository _repo = Get.find<IRoleRepository>();

  @override
  void onInit() {
    super.onInit();
    loadDetails();
  }

  void setTabIndex(int index) => selectedTabIndex.value = index;

  Future<void> loadDetails() async {
    isLoading.value = true;
    try {
      final model = await _repo.getById(id);
      if (model == null) {
        AppSnackBar.showError('Role not found.');
        isLoading.value = false;
        return;
      }
      role.value = model;
    } catch (e) {
      AppSnackBar.showError('Failed to load role: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void goToEdit() => Get.toNamed(AppRoutes.role.edit(id));

  Future<void> delete(BuildContext context) async {
    final confirmed = await AppDialog.showDelete(
      context: context,
      title: "Delete Role",
      content:
          "Are you sure you want to delete this role? This action is irreversible.",
      confirmText: "Delete",
    );

    if (confirmed != true) return;

    try {
      final res = await _repo.delete(id);
      if (res.success) {
        AppSnackBar.showSuccess("Role deleted successfully");
        Get.back();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to delete role");
    }
  }
}
