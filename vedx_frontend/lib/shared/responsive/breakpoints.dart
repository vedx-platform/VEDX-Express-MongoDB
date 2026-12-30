// lib/design_system/core/breakpoints.dart
import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

/// Screen size categories
enum ScreenSize {
  mobile, // < 600px
  tablet, // 600px - 1024px
  desktop, // > 1024px
}

/// Responsive breakpoint utilities
class Breakpoints {
  static ScreenSize getScreenSize(double width) {
    if (width < 600) return ScreenSize.mobile;
    if (width < 1024) return ScreenSize.tablet;
    return ScreenSize.desktop;
  }

  static ScreenSize getScreenSizeFromContext(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return getScreenSize(width);
  }

  static bool isMobile(BuildContext context) {
    return getScreenSizeFromContext(context) == ScreenSize.mobile;
  }

  static bool isTablet(BuildContext context) {
    return getScreenSizeFromContext(context) == ScreenSize.tablet;
  }

  static bool isDesktop(BuildContext context) {
    return getScreenSizeFromContext(context) == ScreenSize.desktop;
  }

  /// Get responsive value based on screen size
  static T responsiveValue<T>({
    required BuildContext context,
    required T mobile,
    required T tablet,
    required T desktop,
  }) {
    final screenSize = getScreenSizeFromContext(context);

    switch (screenSize) {
      case ScreenSize.mobile:
        return mobile;
      case ScreenSize.tablet:
        return tablet;
      case ScreenSize.desktop:
        return desktop;
    }
  }

  /// Get column count for grid layouts
  static int getColumnCount(BuildContext context) {
    final screenSize = getScreenSizeFromContext(context);

    switch (screenSize) {
      case ScreenSize.mobile:
        return 4;
      case ScreenSize.tablet:
        return 8;
      case ScreenSize.desktop:
        return 12;
    }
  }

  /// Get gutter/spacing for grid layouts
  static double getGutter(BuildContext context) {
    final screenSize = getScreenSizeFromContext(context);

    switch (screenSize) {
      case ScreenSize.mobile:
        return AppSpacing.md;
      case ScreenSize.tablet:
        return AppSpacing.lg;
      case ScreenSize.desktop:
        return AppSpacing.xl;
    }
  }

  /// Get margin for containers
  static double getMargin(BuildContext context) {
    final screenSize = getScreenSizeFromContext(context);

    switch (screenSize) {
      case ScreenSize.mobile:
        return AppSpacing.md;
      case ScreenSize.tablet:
        return AppSpacing.lg;
      case ScreenSize.desktop:
        return AppSpacing.xl;
    }
  }
}
