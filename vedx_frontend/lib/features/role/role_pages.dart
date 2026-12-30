import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/presentation/middleware/permission_middleware.dart';
import 'package:vedx_frontend/features/role/presentation/role_detail/role_detail_binding.dart';
import 'package:vedx_frontend/features/role/presentation/role_detail/role_detail_page.dart';
import 'package:vedx_frontend/features/role/presentation/role_form/role_form_binding.dart';
import 'package:vedx_frontend/features/role/presentation/role_form/role_form_page.dart';
import 'package:vedx_frontend/features/role/presentation/role_list/role_list_binding.dart';
import 'package:vedx_frontend/features/role/presentation/role_list/role_list_page.dart';

class RolePages {
  RolePages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.role.list,
      page: () => const RoleListPage(),
      binding: RoleListBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.roleRead),
      ],
    ),
    GetPage(
      name: AppRoutes.role.add,
      page: () => const RoleFormPage(),
      binding: RoleFormBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.roleCreate),
      ],
    ),
    GetPage(
      name: AppRoutes.role.editPattern,
      page: () => const RoleFormPage(),
      binding: RoleFormBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.roleUpdate),
      ],
    ),
    GetPage(
      name: AppRoutes.role.detailsPattern,
      page: () => const RoleDetailsPage(),
      binding: RoleDetailsBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.roleRead),
      ],
    ),
  ];
}
