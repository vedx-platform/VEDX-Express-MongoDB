import 'package:get/get.dart';
import 'package:vedx_frontend/features/explore/presentation/explore/explore_binding.dart';
import 'package:vedx_frontend/features/explore/presentation/explore/explore_page.dart';

class ExplorePages {
  ExplorePages._();

  static final routes = <GetPage>[
    GetPage(
      name: '/explore',
      page: () => const ExplorePage(),
      binding: ExploreBinding(),
    ),
  ];
}
