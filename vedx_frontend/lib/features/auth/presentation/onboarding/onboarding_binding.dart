import 'package:get/get.dart';

import 'package:vedx_frontend/features/auth/presentation/onboarding/onboarding_controller.dart';

class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OnboardingController>(() => OnboardingController());
  }
}
