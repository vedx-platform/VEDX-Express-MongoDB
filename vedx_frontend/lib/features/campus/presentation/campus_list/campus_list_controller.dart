import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/core/pagination/pagination_controller.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_list_model.dart';
import 'package:vedx_frontend/features/campus/domain/repositories/i_campus_repository.dart';

class CampusListController extends GetxController {
  final ICampusRepository _repo = Get.find<ICampusRepository>();

  late final PaginationController<CampusListModel> pagination;

  @override
  void onInit() {
    super.onInit();

    pagination = PaginationController<CampusListModel>(
      fetch: ({cursor, search, filters, sortOrder}) {
        return _repo.list(
          queryParameters: {'cursor': cursor, 'search': search, ...?filters},
        );
      },
    );
  }

  Future<void> setPrimary(BuildContext context, String id) async {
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
        pagination.loadInitial();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to set primary campus");
    }
  }

  Future<void> delete(BuildContext context, String id) async {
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
        pagination.loadInitial();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to delete campus");
    }
  }

  @override
  void onClose() {
    pagination.dispose();
    super.onClose();
  }
}
