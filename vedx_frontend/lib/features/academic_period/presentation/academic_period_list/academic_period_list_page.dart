import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/shared/widgets/generic_list_page.dart';
import 'package:vedx_frontend/features/academic_period/data/models/academic_period_model.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_list/academic_period_list_controller.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_list/academic_period_tile.dart';

class AcademicPeriodListPage extends GetView<AcademicPeriodListController> {
  const AcademicPeriodListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppGenericListPage<AcademicPeriodModel>(
      isSliver: true,
      title: "Academic Periods",
      subtitle: "Track terms, semesters, and academic timelines",
      controller: controller.pagination,
      enableSearch: true,
      enableSorting: true,
      illustration: Icon(
        Icons.date_range_rounded,
        size: 70,
        color: Colors.white.withValues(alpha: 0.24),
      ),
      itemBuilder: (context, period, index) {
        return AcademicPeriodTile(period: period, controller: controller);
      },
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed(AppRoutes.academicPeriod.add);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
