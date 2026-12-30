import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/shared/widgets/generic_list_page.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_list_model.dart';
import 'package:vedx_frontend/features/campus/presentation/campus_list/campus_list_controller.dart';
import 'package:vedx_frontend/features/campus/presentation/campus_list/campus_tile.dart';

class CampusListPage extends GetView<CampusListController> {
  const CampusListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppGenericListPage<CampusListModel>(
      isSliver: true,
      title: "Campuses",
      subtitle: "Overview and manage institutional campus branches",
      controller: controller.pagination,
      enableSearch: true,
      enableSorting: true,
      illustration: Icon(
        Icons.location_city_rounded,
        size: 70,
        color: Colors.white.withValues(alpha: 0.24),
      ),
      itemBuilder: (context, campus, index) {
        return CampusTileCard(
          campus: campus,
          onTap: () {
            Get.toNamed(AppRoutes.campus.details(campus.id));
          },
        );
      },
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed(AppRoutes.campus.add);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
