import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/debug/navigation_screen.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';

class CommonPages {
  CommonPages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.common.navigation,
      page: () => kDebugMode
          ? const NavigationScreen()
          : const AppStateView(type: AppStateViewType.noPermission),
    ),
    GetPage(
      name: AppRoutes.common.permissionDenied,
      page: () => const AppStateView(type: AppStateViewType.noPermission),
    ),
    GetPage(
      name: AppRoutes.common.tempPopUp,
      page: () => const AppStateView(type: AppStateViewType.noPermission),
    ),
  ];
}
