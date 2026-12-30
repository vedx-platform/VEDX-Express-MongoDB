import 'package:flutter/material.dart';

final class AppTabBarTheme {
  AppTabBarTheme._();

  static TabBarThemeData build(ColorScheme colors, TextTheme textTheme) {
    return TabBarThemeData(
      indicatorSize: TabBarIndicatorSize.tab,
      labelStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      unselectedLabelStyle: textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w500,
        fontSize: 13,
      ),
      labelColor: colors.primary,
      unselectedLabelColor: colors.onSurfaceVariant,
      labelPadding: EdgeInsets.zero,
    );
  }
}
