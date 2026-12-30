import 'package:vedx_frontend/core/storage/hive_service.dart';

class SettingsStorage {
  // ================== STORAGE KEYS ==================
  static const String _languageKey = 'APP_LANGUAGE';
  static const String _onboardingKey = 'APP_ONBOARDING_DONE';

  // ================== LANGUAGE ==================
  static String get language =>
      HiveService.read<String>(
        HiveService.settingsBox,
        _languageKey,
        defaultValue: 'en',
      ) ??
      'en';

  static Future<void> setLanguage(String value) =>
      HiveService.write(HiveService.settingsBox, _languageKey, value);

  // ================== ONBOARDING ==================
  static bool get onboardingDone =>
      HiveService.read<bool>(
        HiveService.settingsBox,
        _onboardingKey,
        defaultValue: false,
      ) ??
      false;

  static Future<void> setOnboardingDone() =>
      HiveService.write(HiveService.settingsBox, _onboardingKey, true);

  // ================== CLEAR ==================
  static Future<void> clearAll() =>
      HiveService.clearBox(HiveService.settingsBox);
}
