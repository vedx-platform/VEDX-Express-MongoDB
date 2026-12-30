import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/splash/presentation/splash/splash_binding.dart';
import 'package:vedx_frontend/features/splash/presentation/splash/splash_page.dart';

class SplashPages {
  SplashPages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.common.splash,
      page: () => const SplashPage(),
      binding: SplashBinding(),
    ),
  ];
}
