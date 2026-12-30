import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/shared/widgets/generic_list_page.dart';
import 'package:vedx_frontend/features/role/data/models/role_list_model.dart';
import 'package:vedx_frontend/features/role/presentation/role_list/role_list_controller.dart';
import 'package:vedx_frontend/features/role/presentation/role_list/role_tile.dart';

class RoleListPage extends GetView<RoleListController> {
  const RoleListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppGenericListPage<RoleListModel>(
      isSliver: true,
      title: "Roles",
      subtitle: "Configure access control and role permissions",
      controller: controller.pagination,
      enableSearch: true,
      enableSorting: true,
      illustration: Icon(
        Icons.admin_panel_settings_rounded,
        size: 70,
        color: Colors.white.withValues(alpha: 0.24),
      ),
      itemBuilder: (context, role, index) {
        return RoleTileCard(
          role: role,
          onTap: () {
            Get.toNamed(AppRoutes.role.details(role.id));
          },
        );
      },
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed(AppRoutes.role.add);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
