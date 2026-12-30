import 'package:get/get.dart';
import 'package:vedx_frontend/features/home/presentation/home/home_binding.dart';
import 'package:vedx_frontend/features/home/presentation/home/home_page.dart';

class HomePages {
  HomePages._();

  static final routes = <GetPage>[
    GetPage(
      name: '/home',
      page: () => const HomePage(),
      binding: HomeBinding(),
    ),
  ];
}
