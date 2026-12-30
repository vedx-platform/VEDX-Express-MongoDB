import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/core/pagination/pagination_controller.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_list_model.dart';
import 'package:vedx_frontend/features/organization/domain/repositories/i_organization_repository.dart';

class OrganizationListController extends GetxController {
  final IOrganizationRepository _repo = Get.find<IOrganizationRepository>();

  late final PaginationController<OrganizationListModel> pagination;

  @override
  void onInit() {
    super.onInit();

    pagination = PaginationController<OrganizationListModel>(
      fetch: ({cursor, search, filters, sortOrder}) {
        return _repo.list(
          queryParameters: {'cursor': ?cursor, 'search': ?search, ...?filters},
        );
      },
    );
  }

  Future<void> verify(BuildContext context, String id, bool verify) async {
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
        pagination.loadInitial();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Operation failed");
    }
  }

  Future<void> suspend(BuildContext context, String id) async {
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
        pagination.loadInitial();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to suspend organization");
    }
  }

  Future<void> activate(String id) async {
    try {
      final res = await _repo.activate(id);
      if (res.success) {
        AppSnackBar.showSuccess("Organization activated");
        pagination.loadInitial();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to activate organization");
    }
  }

  Future<void> delete(BuildContext context, String id) async {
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
        pagination.loadInitial();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to delete organization");
    }
  }

  @override
  void onClose() {
    pagination.dispose();
    super.onClose();
  }
}
