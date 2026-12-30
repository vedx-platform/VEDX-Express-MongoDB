import 'package:get/get.dart';
import 'package:vedx_frontend/app/localization/en_us.dart';
import 'package:vedx_frontend/app/localization/hi_in.dart';

class VedxTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {'en_US': enUS, 'hi_IN': hiIN};
}

// Text('welcome'.tr);           // Automatically changes based on selected locale
// Text('login'.tr);             // Shows Login / लॉगिन
// Text('something_went_wrong'.tr);
//
//
// // To Hindi
// Get.updateLocale(const Locale('hi', 'IN'));
//
// // To English
// Get.updateLocale(const Locale('en', 'US'));
