import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_list_model.dart';
import 'package:vedx_frontend/features/campus/domain/repositories/i_campus_repository.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_full_model.dart';
import 'package:vedx_frontend/features/organization/domain/repositories/i_organization_repository.dart';
import 'package:vedx_frontend/features/role/data/models/role_list_model.dart';
import 'package:vedx_frontend/features/role/domain/repositories/i_role_repository.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/utils/url_launcher_utils.dart';

class OrganizationDetailsController extends GetxController {
  final String id;

  OrganizationDetailsController({required this.id});

  final RxBool isLoading = true.obs;
  final Rx<OrganizationFullModel?> organization = Rx<OrganizationFullModel?>(
    null,
  );

  final RxList<CampusListModel> campuses = <CampusListModel>[].obs;
  final RxBool isCampusesLoading = false.obs;

  final RxList<RoleListModel> roles = <RoleListModel>[].obs;
  final RxBool isRolesLoading = false.obs;

  final IOrganizationRepository _repo = Get.find<IOrganizationRepository>();
  final ICampusRepository _campusRepo = Get.find<ICampusRepository>();
  final IRoleRepository _roleRepo = Get.find<IRoleRepository>();

  @override
  void onInit() {
    super.onInit();
    loadDetails();
  }

  /* ─── Interactive actions ─────────────────────────────────────────────── */
  void callPhone(String? phone) => UrlLauncherUtils.launchPhone(phone);
  void sendEmail(String? email) => UrlLauncherUtils.launchEmail(email);
  void openWebsite(String? url) => UrlLauncherUtils.launchBrowser(url);

  /* ─── Load ────────────────────────────────────────────────────────────── */
  Future<void> loadDetails() async {
    isLoading.value = true;
    try {
      final model = await _repo.getById(id);
      if (model == null) {
        AppSnackBar.showError('Organization not found.');
        isLoading.value = false;
        return;
      }
      organization.value = model;

      await Future.wait([loadCampuses(), loadRoles()]);
    } catch (e) {
      AppSnackBar.showError('Failed to load organization: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCampuses() async {
    isCampusesLoading.value = true;
    try {
      final res = await _campusRepo.list(
        queryParameters: {'organizationId': id},
      );
      campuses.assignAll(res.items);
    } catch (_) {
      campuses.clear();
    } finally {
      isCampusesLoading.value = false;
    }
  }

  Future<void> loadRoles() async {
    isRolesLoading.value = true;
    try {
      final res = await _roleRepo.list(queryParameters: {'organizationId': id});
      roles.assignAll(res.items);
    } catch (_) {
      roles.clear();
    } finally {
      isRolesLoading.value = false;
    }
  }

  /* ─── Navigation ──────────────────────────────────────────────────────── */
  void goToEdit() => Get.toNamed(AppRoutes.organization.edit(id));

  /* ─── Administrative actions ─────────────────────────────────────────────── */
  Future<void> verify(BuildContext context, bool verify) async {
    final confirmed = await AppDialog.showConfirm(
      context: context,
      title: verify ? "Verify Organization" : "Unverify Organization",
      content: verify
          ? "Are you sure you want to verify this organization? This will allow them to access all features."
          : "Are you sure you want to unverify this organization?",
      confirmText: verify ? "Verify" : "Unverify",
    );

    if (confirmed != true) return;

    try {
      final res = await _repo.verify(id);
      if (res.success) {
        AppSnackBar.showSuccess(
          verify ? "Organization verified" : "Organization unverified",
        );
        loadDetails();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Operation failed");
    }
  }

  Future<void> suspend(BuildContext context) async {
    final confirmed = await AppDialog.showDestructiveConfirm(
      context: context,
      title: "Suspend Organization",
      content:
          "Are you sure you want to suspend this organization? All their users will lose access.",
      confirmText: "Suspend",
    );

    if (confirmed != true) return;

    try {
      final res = await _repo.suspend(id);
      if (res.success) {
        AppSnackBar.showSuccess("Organization suspended");
        loadDetails();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to suspend organization");
    }
  }

  Future<void> activate() async {
    try {
      final res = await _repo.activate(id);
      if (res.success) {
        AppSnackBar.showSuccess("Organization activated");
        loadDetails();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to activate organization");
    }
  }

  Future<void> delete(BuildContext context) async {
    final confirmed = await AppDialog.showDelete(
      context: context,
      title: "Delete Organization",
      content:
          "Are you sure you want to delete this organization? This action is irreversible.",
      confirmText: "Delete",
    );

    if (confirmed != true) return;

    try {
      final res = await _repo.delete(id);
      if (res.success) {
        AppSnackBar.showSuccess("Organization deleted successfully");
        Get.back();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to delete organization");
    }
  }
}
