import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/bindings/initial_bindings.dart';
import 'package:vedx_frontend/app/localization/vedx_translations.dart';
import 'package:vedx_frontend/app/routes/app_pages.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/theme/presentation/controllers/theme_controller.dart';
import 'package:vedx_frontend/shared/utils/navigation_utils.dart';

class VedxApp extends StatelessWidget {
  const VedxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => GetMaterialApp(
        navigatorKey: NavigationUtils.navigatorKey,
        title: 'VEDX',
        debugShowCheckedModeBanner: false,
        initialBinding: InitialBindings(),
        theme: ThemeController.instance.currentTheme,
        darkTheme: ThemeController.instance.currentTheme,
        themeMode: ThemeController.instance.isDarkMode
            ? ThemeMode.dark
            : ThemeMode.light,
        // 🧭 Navigation
        getPages: AppPages.routes,
        initialRoute: AppRoutes.common.splash,

        defaultTransition: Transition.rightToLeft,
        transitionDuration: const Duration(milliseconds: 300),

        // 🌍 Localization
        translations: VedxTranslations(),
        locale: const Locale('en', 'US'),
        fallbackLocale: const Locale('en', 'US'),
        supportedLocales: const [Locale('en', 'US'), Locale('hi', 'IN')],
      ),
    );
  }
}
