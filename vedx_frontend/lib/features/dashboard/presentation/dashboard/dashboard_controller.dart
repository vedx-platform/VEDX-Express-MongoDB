import 'package:get/get.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/home/presentation/home/home_controller.dart';
import 'package:vedx_frontend/features/user/presentation/user_details/user_details_controller.dart';

class DashboardController extends GetxController {
  final RxInt currentIndex = 0.obs;

  /// 🔹 Track which tabs have been initialized to avoid redundant calls
  final Set<int> _initializedTabs = {};

  @override
  void onInit() {
    super.onInit();
    // 🚀 Load the first tab (Home) immediately
    _loadTabContent(0);
  }

  void changeTab(int index) {
    currentIndex.value = index;
    _loadTabContent(index);
  }

  /// 🔹 Lazy load content only when the tab is first visited
  void _loadTabContent(int index) {
    if (_initializedTabs.contains(index)) return;

    _initializedTabs.add(index);

    switch (index) {
      case 0:
        Get.find<HomeController>().loadInitialData();
        break;
      case 1:
        // Explore is static for now, but could load here
        break;
      case 2:
        // Chat load if needed
        break;
      case 3:
        Get.find<UserDetailsController>().loadUserDetails(
          AuthStorage.activeUserId ?? '',
        );
        break;
    }
  }
}
