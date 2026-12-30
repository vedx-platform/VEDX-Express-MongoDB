import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/membership_permission_management/membership_permission_management_binding.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/membership_permission_management/membership_permission_management_page.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/permission_management_binding.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/permission_management_page.dart';

class PermissionPages {
  PermissionPages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.common.myPermissions,
      page: () => const PermissionManagementPage(),
      binding: PermissionManagementBinding(),
    ),
    GetPage(
      name: AppRoutes.common.manageMembershipPermissions,
      page: () => const MembershipPermissionManagementPage(),
      binding: MembershipPermissionManagementBinding(),
    ),
  ];
}
