import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/downloads/presentation/bindings/downloads_binding.dart';
import 'package:vedx_frontend/features/downloads/presentation/downloads/downloads_page.dart';

class DownloadsPages {
  DownloadsPages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.common.downloads,
      page: () => const DownloadsPage(),
      binding: DownloadsBinding(),
    ),
  ];
}
