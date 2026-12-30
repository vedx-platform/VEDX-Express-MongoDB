import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_list_model.dart';
import 'package:vedx_frontend/features/organization/presentation/screens/organization_list/organization_list_controller.dart';
import 'package:vedx_frontend/features/organization/presentation/widgets/organization_tile.dart';
import 'package:vedx_frontend/shared/widgets/generic_list_page.dart';

class OrganizationListPage extends GetView<OrganizationListController> {
  const OrganizationListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppGenericListPage<OrganizationListModel>(
      isSliver: true,
      title: "Organizations",
      subtitle: "Manage organizations and institutional structures",
      controller: controller.pagination,
      enableSearch: true,
      enableSorting: true,
      illustration: Icon(
        Icons.corporate_fare_rounded,
        size: 70,
        color: Colors.white.withValues(alpha: 0.24),
      ),

      itemBuilder: (context, org, index) {
        return OrganizationTileCard(
          org: org,
          onTap: () {
            Get.toNamed(AppRoutes.organization.details(org.id));
          },
        );
      },

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed(AppRoutes.organization.add);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
