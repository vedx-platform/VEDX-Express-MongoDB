import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/dashboard/presentation/dashboard/dashboard_binding.dart';
import 'package:vedx_frontend/features/dashboard/presentation/dashboard/dashboard_page.dart';

class DashboardPages {
  DashboardPages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.common.dashboard,
      page: () => const DashboardPage(),
      binding: DashboardBinding(),
    ),
  ];
}
