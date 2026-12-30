import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/presentation/middleware/permission_middleware.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_detail/academic_period_detail_binding.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_detail/academic_period_detail_page.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_form/academic_period_form_binding.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_form/academic_period_form_page.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_list/academic_period_list_binding.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_list/academic_period_list_page.dart';

class AcademicPeriodPages {
  AcademicPeriodPages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.academicPeriod.list,
      page: () => const AcademicPeriodListPage(),
      binding: AcademicPeriodListBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.academicPeriodRead),
      ],
    ),
    GetPage(
      name: AppRoutes.academicPeriod.add,
      page: () => const AcademicPeriodFormPage(),
      binding: AcademicPeriodFormBinding(),
      middlewares: [
        PermissionMiddleware(
          requiredPermission: Permission.academicPeriodCreate,
        ),
      ],
    ),
    GetPage(
      name: AppRoutes.academicPeriod.editPattern,
      page: () => const AcademicPeriodFormPage(),
      binding: AcademicPeriodFormBinding(),
      middlewares: [
        PermissionMiddleware(
          requiredPermission: Permission.academicPeriodUpdate,
        ),
      ],
    ),
    GetPage(
      name: AppRoutes.academicPeriod.detailsPattern,
      page: () => const AcademicPeriodDetailsPage(),
      binding: AcademicPeriodDetailsBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.academicPeriodRead),
      ],
    ),
  ];
}
