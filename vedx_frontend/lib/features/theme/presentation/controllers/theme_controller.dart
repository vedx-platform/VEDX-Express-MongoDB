// core/themes/theme_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/features/theme/data/models/theme_config.dart';
import 'package:vedx_frontend/features/theme/data/services/theme_storage.dart';
import 'package:vedx_frontend/app/theme/app_theme.dart';

class ThemeController extends GetxController {
  static ThemeController get instance => Get.find<ThemeController>();

  final ThemeStorage _storage = ThemeStorage();

  final Rx<AppThemeConfig> _config = const AppThemeConfig().obs;
  final Rx<ThemeData> _currentTheme = ThemeData.light().obs;
  final Rx<Brightness> _systemBrightness = Brightness.light.obs;

  AppThemeConfig get config => _config.value;
  ThemeData get currentTheme => _currentTheme.value;
  bool get isDarkMode => _currentTheme.value.brightness == Brightness.dark;

  @override
  void onInit() {
    super.onInit();
    init();
  }

  Future<void> init() async {
    _loadConfig();
    _updateSystemBrightness();
    _setupBrightnessListener();
  }

  void _loadConfig() {
    final savedConfig = _storage.loadThemeConfig();
    if (savedConfig != null) {
      _config.value = savedConfig;
    }
    _applyConfig();
  }

  void _applyConfig() {
    final brightness = _getEffectiveBrightness();
    final themeData = brightness == Brightness.dark
        ? AppTheme.dark(primaryColor: _config.value.primaryColor)
        : AppTheme.light(primaryColor: _config.value.primaryColor);

    _currentTheme.value = themeData;

    Get.changeTheme(themeData);
    Get.changeThemeMode(_config.value.themeMode);
  }

  Brightness _getEffectiveBrightness() {
    switch (_config.value.themeMode) {
      case ThemeMode.light:
        return Brightness.light;
      case ThemeMode.dark:
        return Brightness.dark;
      case ThemeMode.system:
        return _systemBrightness.value;
    }
  }

  void _updateSystemBrightness() {
    _systemBrightness.value = Brightness.light;
  }

  void _setupBrightnessListener() {}

  Future<void> changeThemeMode(ThemeMode themeMode) async {
    _config.value = _config.value.copyWith(themeMode: themeMode);
    await _storage.updateThemeMode(themeMode);
    _applyConfig();
  }

  Future<void> changePrimaryColor(Color color) async {
    _config.value = _config.value.copyWith(primaryColor: color);
    await _storage.updatePrimaryColor(color);
    _applyConfig();
  }

  Future<void> resetToDefaults() async {
    _config.value = const AppThemeConfig();
    await _storage.resetToDefaults();
    _applyConfig();
  }

  Future<void> toggleDarkMode() async {
    final newMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    await changeThemeMode(newMode);
  }

  void updateSystemBrightness(Brightness brightness) {
    _systemBrightness.value = brightness;
    if (_config.value.themeMode == ThemeMode.system) {
      _applyConfig();
    }
  }

  bool isThemeModeSelected(ThemeMode mode) => _config.value.themeMode == mode;
  bool isPrimaryColorSelected(Color color) =>
      _config.value.primaryColor == color;
}
