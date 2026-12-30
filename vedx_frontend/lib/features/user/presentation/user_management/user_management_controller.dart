import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/shared/enums/sort_order_enum.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/core/pagination/pagination_controller.dart';
import 'package:vedx_frontend/features/user/data/models/user_list_model.dart';
import 'package:vedx_frontend/features/user/domain/repositories/i_user_repository.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

class UserManagementController extends GetxController {
  final IUserRepository _repository;

  UserManagementController(this._repository);

  late final PaginationController<UserListModel> pagination;

  @override
  void onInit() {
    super.onInit();
    pagination = PaginationController<UserListModel>(fetch: _fetchUsers);
  }

  Future<PaginatedResponse<UserListModel>> _fetchUsers({
    String? cursor,
    String? search,
    Map<String, dynamic>? filters,
    SortOrder? sortOrder,
  }) async {
    final query = <String, dynamic>{
      'cursor': ?cursor,
      'search': ?search,
      if (sortOrder != null)
        'sortOrder': sortOrder == SortOrder.desc ? 'desc' : 'asc',
      ...?filters,
    };

    return await _repository.list(queryParameters: query);
  }

  @override
  void onClose() {
    pagination.dispose();
    super.onClose();
  }

  // --- Actions ---

  Future<void> _handleAction(
    BuildContext context,
    Future<ApiResponse> Function() action,
    String successMessage, {
    required String title,
    String? content,
    IconData? icon,
    bool isDestructive = false,
  }) async {
    final bool? confirmed;
    if (isDestructive) {
      confirmed = await AppDialog.showDestructiveConfirm(
        context: context,
        title: title,
        content: content,
        icon: icon ?? Icons.warning_amber_rounded,
      );
    } else {
      confirmed = await AppDialog.showConfirm(
        context: context,
        title: title,
        content: content,
        icon: icon,
      );
    }

    if (confirmed != true) return;

    try {
      final res = await action();
      if (res.success) {
        AppSnackBar.showSuccess(successMessage);
        pagination.loadInitial();
      } else {
        AppSnackBar.showError(res.message);
      }
    } catch (e) {
      AppSnackBar.showError('Operation failed');
    }
  }

  Future<void> block(BuildContext context, String id) async {
    await _handleAction(
      context,
      () => _repository.block(id, 'Admin action'),
      'User blocked successfully',
      title: 'Block User',
      content: 'Are you sure you want to block this user?',
      isDestructive: true,
      icon: Icons.block,
    );
  }

  Future<void> unblock(BuildContext context, String id) async {
    await _handleAction(
      context,
      () => _repository.unblock(id),
      'User unblocked successfully',
      title: 'Unblock User',
      content: 'Are you sure you want to unblock this user?',
      icon: Icons.lock_open,
    );
  }

  Future<void> suspend(BuildContext context, String id) async {
    await _handleAction(
      context,
      () => _repository.suspend(id, 'Admin action', '7d'),
      'User suspended successfully',
      title: 'Suspend User',
      content: 'Are you sure you want to suspend this user?',
      icon: Icons.pause_circle_outline,
    );
  }

  Future<void> activate(BuildContext context, String id) async {
    await _handleAction(
      context,
      () => _repository.activate(id),
      'User activated successfully',
      title: 'Activate User',
      content: 'Are you sure you want to activate this user?',
      icon: Icons.play_circle_outline,
    );
  }

  Future<void> restore(BuildContext context, String id) async {
    await _handleAction(
      context,
      () => _repository.restore(id),
      'User restored successfully',
      title: 'Restore User',
      content: 'Are you sure you want to restore this user?',
      icon: Icons.restore,
    );
  }

  Future<void> deleteUser(BuildContext context, String id) async {
    await _handleAction(
      context,
      () => _repository.deleteUser(id),
      'User deleted successfully',
      title: 'Delete User',
      content:
          'Are you sure you want to delete this user? This is a soft-delete.',
      isDestructive: true,
      icon: Icons.delete_outline,
    );
  }
}
