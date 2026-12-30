import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/core/pagination/pagination_controller.dart';
import 'package:vedx_frontend/features/role/data/models/role_list_model.dart';
import 'package:vedx_frontend/features/role/domain/repositories/i_role_repository.dart';

class RoleListController extends GetxController {
  final IRoleRepository _repo = Get.find<IRoleRepository>();

  late final PaginationController<RoleListModel> pagination;

  @override
  void onInit() {
    super.onInit();

    pagination = PaginationController<RoleListModel>(
      fetch: ({cursor, search, filters, sortOrder}) {
        return _repo.list(
          queryParameters: {'cursor': cursor, 'search': search, ...?filters},
        );
      },
    );
  }

  Future<void> delete(BuildContext context, String id) async {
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
        pagination.loadInitial();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError("Failed to delete role");
    }
  }

  @override
  void onClose() {
    pagination.dispose();
    super.onClose();
  }
}
