import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/presentation/middleware/permission_middleware.dart';
import 'package:vedx_frontend/features/organization/presentation/screens/organization_detail/organization_detail_binding.dart';
import 'package:vedx_frontend/features/organization/presentation/screens/organization_detail/organization_detail_page.dart';
import 'package:vedx_frontend/features/organization/presentation/screens/organization_form/organization_form_binding.dart';
import 'package:vedx_frontend/features/organization/presentation/screens/organization_form/organization_form_page.dart';
import 'package:vedx_frontend/features/organization/presentation/screens/organization_list/organization_list_binding.dart';
import 'package:vedx_frontend/features/organization/presentation/screens/organization_list/organization_list_page.dart';

class OrganizationPages {
  OrganizationPages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.organization.list,
      page: () => OrganizationListPage(),
      binding: OrganizationListBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.organizationRead),
      ],
    ),
    GetPage(
      name: AppRoutes.organization.add,
      page: () => OrganizationFormPage(),
      binding: OrganizationFormBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.organizationCreate),
      ],
    ),
    GetPage(
      name: AppRoutes.organization.editPattern,
      page: () => OrganizationFormPage(),
      binding: OrganizationFormBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.organizationUpdate),
      ],
    ),
    GetPage(
      name: AppRoutes.organization.detailsPattern,
      page: () => OrganizationDetailsPage(),
      binding: OrganizationDetailsBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.organizationRead),
      ],
    ),
  ];
}
