import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/presentation/middleware/permission_middleware.dart';
import 'package:vedx_frontend/features/campus/presentation/campus_detail/campus_detail_binding.dart';
import 'package:vedx_frontend/features/campus/presentation/campus_detail/campus_detail_page.dart';
import 'package:vedx_frontend/features/campus/presentation/campus_form/campus_form_binding.dart';
import 'package:vedx_frontend/features/campus/presentation/campus_form/campus_form_page.dart';
import 'package:vedx_frontend/features/campus/presentation/campus_list/campus_list_binding.dart';
import 'package:vedx_frontend/features/campus/presentation/campus_list/campus_list_page.dart';

class CampusPages {
  CampusPages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.campus.list,
      page: () => const CampusListPage(),
      binding: CampusListBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.campusRead),
      ],
    ),
    GetPage(
      name: AppRoutes.campus.add,
      page: () => const CampusFormPage(),
      binding: CampusFormBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.campusCreate),
      ],
    ),
    GetPage(
      name: AppRoutes.campus.editPattern,
      page: () => const CampusFormPage(),
      binding: CampusFormBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.campusUpdate),
      ],
    ),
    GetPage(
      name: AppRoutes.campus.detailsPattern,
      page: () => const CampusDetailsPage(),
      binding: CampusDetailsBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.campusRead),
      ],
    ),
  ];
}
