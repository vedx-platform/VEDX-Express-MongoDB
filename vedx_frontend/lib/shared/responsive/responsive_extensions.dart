import 'package:flutter/material.dart';
import 'package:vedx_frontend/shared/responsive/breakpoints.dart';

/// Extension on BuildContext to provide quick and clean responsive calls
extension ResponsiveBuildContext on BuildContext {
  /// Screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Active Screen size category (mobile, tablet, desktop)
  ScreenSize get screenSize => Breakpoints.getScreenSize(screenWidth);

  /// True if current screen is classified as mobile
  bool get isMobile => screenSize == ScreenSize.mobile;

  /// True if current screen is classified as tablet
  bool get isTablet => screenSize == ScreenSize.tablet;

  /// True if current screen is classified as desktop
  bool get isDesktop => screenSize == ScreenSize.desktop;

  /// Dynamically select a value depending on the current active screen size
  T responsive<T>({required T mobile, T? tablet, T? desktop}) {
    final size = screenSize;
    switch (size) {
      case ScreenSize.mobile:
        return mobile;
      case ScreenSize.tablet:
        return tablet ?? mobile;
      case ScreenSize.desktop:
        return desktop ?? tablet ?? mobile;
    }
  }
}
