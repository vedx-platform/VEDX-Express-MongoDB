import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/theme/presentation/screens/theme_setting_page.dart';

class ThemePages {
  ThemePages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.common.themeSetting,
      page: () => ThemeSettingsPage(),
    ),
  ];
}
