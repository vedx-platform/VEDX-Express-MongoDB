// scaffold.dart
import 'package:flutter/material.dart';

import '../widgets/glass.dart'; // provides AppBackdrop

class AppScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  /// Solid background color. Used only when [useDefaultBackdrop] is false
  /// and no [background] override is provided.
  final Color? backgroundColor;

  /// Optional background override. Takes precedence over the default
  /// [AppBackdrop]. Use this for one-off custom backgrounds on a page.
  final Widget? background;

  /// When true (default), the scaffold paints [AppBackdrop] behind the body.
  /// Set to false to fall back to the original flat [backgroundColor].
  final bool useDefaultBackdrop;

  /// Forwarded to the default [AppBackdrop] — hides the ambient orbs while
  /// keeping the gradient. Ignored when [background] is provided.
  final bool? showOrbs;

  /// Forwarded to the default [AppBackdrop] — scales orb alpha.
  /// Ignored when [background] is provided.
  final double orbOpacity;

  final bool extendBodyBehindAppBar;
  final Drawer? drawer;
  final bool? resizeToAvoidBottomInset;

  const AppScaffold({
    super.key,
    this.appBar,
    this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.background,
    this.useDefaultBackdrop = true,
    this.showOrbs,
    this.orbOpacity = 1.0,
    this.extendBodyBehindAppBar = false,
    this.drawer,
    this.resizeToAvoidBottomInset,
  });

  @override
  Widget build(BuildContext context) {
    final Widget? backgroundLayer =
        background ??
        (useDefaultBackdrop
            ? AppBackdrop(showOrbs: showOrbs, orbOpacity: orbOpacity)
            : null);

    if (backgroundLayer == null) {
      return Scaffold(
        extendBodyBehindAppBar: extendBodyBehindAppBar,
        backgroundColor: backgroundColor,
        appBar: appBar,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomNavigationBar,
        body: body,
        drawer: drawer,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: extendBodyBehindAppBar,
      backgroundColor: Colors.transparent,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      drawer: drawer,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(child: backgroundLayer),
          if (body != null) body!,
        ],
      ),
    );
  }
}
