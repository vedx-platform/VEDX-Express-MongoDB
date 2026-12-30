import 'package:flutter/material.dart';
import 'package:vedx_frontend/core/storage/hive_service.dart';
import 'package:vedx_frontend/features/theme/data/models/theme_config.dart';

class ThemeStorage {
  static const String _configKey = 'app_theme_config';

  Future<void> saveThemeConfig(AppThemeConfig config) async {
    await HiveService.write(HiveService.themeBox, _configKey, config.toJson());
  }

  AppThemeConfig? loadThemeConfig() {
    final data = HiveService.read<dynamic>(HiveService.themeBox, _configKey);

    if (data != null && data is Map) {
      return AppThemeConfig.fromJson(Map<String, dynamic>.from(data));
    }
    return null;
  }

  Future<void> clearThemeConfig() async {
    await HiveService.delete(HiveService.themeBox, _configKey);
  }

  Future<void> updateThemeMode(ThemeMode themeMode) async {
    final current = loadThemeConfig() ?? const AppThemeConfig();
    await saveThemeConfig(current.copyWith(themeMode: themeMode));
  }

  Future<void> updatePrimaryColor(Color color) async {
    final current = loadThemeConfig() ?? const AppThemeConfig();
    await saveThemeConfig(current.copyWith(primaryColor: color));
  }

  Future<void> resetToDefaults() async {
    await saveThemeConfig(const AppThemeConfig());
  }

  bool get isDarkModeEnabled {
    final config = loadThemeConfig();
    if (config == null) return false;

    switch (config.themeMode) {
      case ThemeMode.dark:
        return true;
      case ThemeMode.light:
      case ThemeMode.system:
        return false;
    }
  }
}
