import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

class AppThemeConfig {
  final ThemeMode themeMode;
  final Color primaryColor;

  const AppThemeConfig({
    this.themeMode = ThemeMode.light,
    this.primaryColor = AppColors.primary500,
  });

  AppThemeConfig copyWith({ThemeMode? themeMode, Color? primaryColor}) {
    return AppThemeConfig(
      themeMode: themeMode ?? this.themeMode,
      primaryColor: primaryColor ?? this.primaryColor,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.index,
      'primaryColor': primaryColor.toARGB32(),
    };
  }

  factory AppThemeConfig.fromJson(Map<String, dynamic> json) {
    return AppThemeConfig(
      themeMode: ThemeMode.values[json['themeMode'] ?? 0],
      primaryColor: Color(
        json['primaryColor'] ?? AppColors.primary500.toARGB32(),
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppThemeConfig &&
        other.themeMode == themeMode &&
        other.primaryColor == primaryColor;
  }

  @override
  int get hashCode {
    return themeMode.hashCode ^ primaryColor.hashCode;
  }
}
