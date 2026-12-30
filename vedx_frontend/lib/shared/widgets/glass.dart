// glass.dart
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

/// Theme-aware gradient + ambient orbs.
///
/// Use as a wrapper: [AppBackdrop] fills the available space and paints the
/// backdrop behind [child]. Omit [child] to use it as a pure background
/// (e.g. inside a `Stack` via `Positioned.fill`).
///
/// Frosted-glass widgets ([GlassContainer], etc.) placed inside [child]
/// get real variation from the gradient + orbs to blur.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({
    super.key,
    this.child,
    this.borderRadius,
    this.showOrbs,
    this.orbOpacity = 1.0,
  });

  /// Content rendered on top of the backdrop. Optional — omit for
  /// background-only usage.
  final Widget? child;

  /// Optional clip radius. When set, the backdrop and [child] are clipped
  /// to this shape (useful for bottom sheets, modals, rounded cards).
  final BorderRadius? borderRadius;

  /// Override orb visibility. Defaults to true in dark mode, false in light.
  final bool? showOrbs;

  /// Scales all orb alpha.
  final double orbOpacity;

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Gradient _gradient(bool isDark) {
    if (isDark) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF101B2E), Color(0xFF0A1322), Color(0xFF05090F)],
        stops: [0.0, 0.55, 1.0],
      );
    }
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFEEF2F8), Color(0xFFEEF2F8)],
      stops: [0.0, 0.55],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark(context);
    final orbs = showOrbs ?? isDark;

    final Widget content = Stack(
      fit: StackFit.expand,
      children: [
        // 1) Base gradient.
        DecoratedBox(decoration: BoxDecoration(gradient: _gradient(isDark))),

        // 2) Ambient orbs (dark mode by default).
        if (orbs)
          Opacity(
            opacity: orbOpacity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _orb(
                  const Alignment(-0.85, -0.95),
                  420,
                  const Color(0xFF2C3E5C),
                  0.55,
                ),
                _orb(
                  const Alignment(0.95, -0.65),
                  320,
                  const Color(0xFF3A3B5C),
                  0.35,
                ),
                _orb(
                  const Alignment(-0.55, 0.40),
                  360,
                  const Color(0xFF274A5A),
                  0.32,
                ),
                _orb(
                  const Alignment(0.90, 0.80),
                  380,
                  const Color(0xFF2C3E5C),
                  0.42,
                ),
                _orb(
                  const Alignment(0.10, 1.15),
                  440,
                  const Color(0xFF32325A),
                  0.30,
                ),
              ],
            ),
          ),

        // 3) Foreground content.
        if (child != null) child!,
      ],
    );

    // Wrap in IgnorePointer only around the backdrop layers — but since
    // child needs to receive gestures, we can't IgnorePointer the whole
    // Stack. Instead, the orb/gradient layers are already non-interactive
    // (DecoratedBox/Container without gesture handlers), so no wrapper is
    // needed. Keep the clip if a radius was provided.
    if (borderRadius == null) return content;
    return ClipRRect(borderRadius: borderRadius!, child: content);
  }

  Widget _orb(Alignment a, double size, Color color, double alpha) {
    return Align(
      alignment: a,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: alpha * orbOpacity),
              color.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 1.0],
          ),
        ),
      ),
    );
  }
}

/// The single canonical frosted-glass container.
///
/// In dark mode (or when [alwaysGlass] is true) it renders a blurred,
/// tinted, hairline-bordered glass surface. In light mode it falls back
/// to a solid surface so the UI stays usable without glass.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,

    // Shape
    this.borderRadius,
    this.shape = BoxShape.rectangle,

    // Glass tokens — tuned for a mature frosted-solid look.
    this.blur = 10,
    this.tint,
    this.tintOpacity = 0.50,

    // Border
    this.hasBorder = true,
    this.borderOpacity = 0.22,
    this.innerHighlightOpacity = 0.06,

    // Shadow
    this.hasShadow = true,
    this.shadows,

    // Layout
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.alignment,

    // Interaction
    this.onTap,

    // Force glass even in light mode (default: dark only)
    this.alwaysGlass = false,
  });

  final Widget child;

  /// Corner radius. Ignored when [shape] is [BoxShape.circle].
  final BorderRadius? borderRadius;

  /// Shape of the glass surface. Use [BoxShape.circle] for round glass.
  final BoxShape shape;

  /// Backdrop blur strength. Lower = tighter, more "frosted solid".
  final double blur;

  /// Base tint color. Defaults to a deep navy (#101A2C).
  final Color? tint;

  /// Tint opacity. Higher = more solid glass body.
  final double tintOpacity;

  /// Whether to draw the border.
  final bool hasBorder;

  /// Border alpha (uses [AppColors.outline]).
  final double borderOpacity;

  /// Inner top highlight alpha (the bevel catch-light).
  final double innerHighlightOpacity;

  /// Whether to draw the drop shadow.
  final bool hasShadow;

  /// Custom shadows override the default glass shadow.
  final List<BoxShadow>? shadows;

  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;

  final VoidCallback? onTap;

  /// When true, the glass treatment is applied in both dark and light themes.
  /// Default false — light mode gets a solid surface.
  final bool alwaysGlass;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final useGlass = alwaysGlass || isDark;
    return useGlass ? _buildGlass(context) : _buildSolid(context);
  }

  BorderRadius _resolveRadius(BuildContext context) {
    if (shape == BoxShape.circle) return BorderRadius.zero;
    final geometry = borderRadius ?? BorderRadius.circular(16);
    return geometry.resolve(Directionality.of(context));
  }

  Widget _buildSolid(BuildContext context) {
    final isCircle = shape == BoxShape.circle;
    final resolvedRadius = _resolveRadius(context);

    // Light mode = flat, solid, no blur.
    // Shadow is intentionally minimal: a single hairline drop, no spread.
    final List<BoxShadow>? solidShadows = hasShadow
        ? (shadows ??
              [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ])
        : null;

    final Widget body = Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      alignment: alignment,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: shape,
        borderRadius: isCircle ? null : resolvedRadius,
        border: hasBorder
            ? Border.all(
                color: AppColors.outline(context).withValues(alpha: 0.3),
                width: 1,
              )
            : null,
        boxShadow: solidShadows,
      ),
      child: child,
    );

    return onTap != null
        ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: body,
          )
        : body;
  }

  Widget _buildGlass(BuildContext context) {
    final isCircle = shape == BoxShape.circle;
    final resolvedRadius = _resolveRadius(context);

    final Color tintColor = tint ?? const Color(0xFF101A2C);
    final Color glassTint = tintColor.withValues(alpha: tintOpacity);

    final BorderSide glassSide = BorderSide(
      color: AppColors.outline(context).withValues(alpha: borderOpacity),
      width: 1,
    );

    // Tighter, grounded shadow — no glow, minimal spread.
    final List<BoxShadow> glassShadows =
        shadows ??
        (hasShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                  spreadRadius: -4,
                ),
              ]
            : const []);

    final Widget glassBody = Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: isCircle ? null : resolvedRadius,
        boxShadow: glassShadows.isEmpty ? null : glassShadows,
      ),
      child: ClipRRect(
        borderRadius: resolvedRadius,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            // 1) Backdrop blur — tighter sigma for frosted-solid feel.
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: const SizedBox.expand(),
              ),
            ),

            // 2) Translucent tint + subtle diagonal gradient + border.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: glassTint,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.06),
                      Colors.white.withValues(alpha: 0.0),
                      Colors.black.withValues(alpha: 0.06),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                  shape: shape,
                  borderRadius: isCircle ? null : resolvedRadius,
                  border: hasBorder ? Border.fromBorderSide(glassSide) : null,
                ),
              ),
            ),

            // 3) Inner top highlight — flat hairline bevel, no gradient painter.
            if (hasBorder && !isCircle)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Container(
                    height: 1,
                    color: Colors.white.withValues(
                      alpha: innerHighlightOpacity,
                    ),
                  ),
                ),
              ),

            // 4) Content.
            Padding(
              padding: padding ?? EdgeInsets.zero,
              child: alignment != null
                  ? Align(alignment: alignment!, child: child)
                  : child,
            ),
          ],
        ),
      ),
    );

    return onTap != null
        ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: glassBody,
          )
        : glassBody;
  }
}
