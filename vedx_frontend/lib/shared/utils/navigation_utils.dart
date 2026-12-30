import 'package:flutter/material.dart';

class NavigationUtils {
  NavigationUtils._();

  /// Global navigator key to access standard navigator state app-wide.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Returns the current global BuildContext if available.
  static BuildContext? get globalContext => navigatorKey.currentContext;

  /// Pops the current route off the navigator.
  static void pop<T>(BuildContext context, [T? result]) {
    Navigator.of(context).pop(result);
  }

  /// Safe navigation to avoid multiple pushes to the same route.
  static void safeNavigate(BuildContext context, String routeName) {
    if (ModalRoute.of(context)?.settings.name != routeName) {
      Navigator.pushNamed(context, routeName);
    }
  }
}
