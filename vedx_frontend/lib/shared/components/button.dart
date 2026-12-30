import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Enums
// ─────────────────────────────────────────────────────────────────────────────

/// Supported button variants.
enum AppButtonVariant { filled, elevated, outlined, text, icon }

/// Supported button sizes.
enum AppButtonSize { small, medium, large }

/// Supported button shapes.
enum AppButtonShape { rectangular, capsule }

// ─────────────────────────────────────────────────────────────────────────────
// AppButton
// ─────────────────────────────────────────────────────────────────────────────

/// A fully custom, theme-aware button built on Material primitives.
///
/// Supports [filled], [elevated], [outlined], [text], and [icon] variants
/// across three sizes and two shapes.
class AppButton extends StatelessWidget {
  // ── Fields ────────────────────────────────────────────────────────────────
  final String? label;
  final VoidCallback? onPressed;
  final IconData? leading;
  final IconData? trailing;
  final IconData? icon;
  final bool isLoading;
  final bool isEnabled;
  final AppButtonSize size;
  final AppButtonVariant variant;
  final AppButtonShape shape;
  final Color? color;
  final Gradient? gradient;
  final String? tooltip;
  final FocusNode? focusNode;
  final bool autofocus;
  final Clip clipBehavior;
  final ButtonStyle? style;
  final bool expand;
  final bool expandHeight;

  // ── Constructor ───────────────────────────────────────────────────────────
  const AppButton({
    super.key,
    this.label,
    this.onPressed,
    this.leading,
    this.trailing,
    this.icon,
    this.isLoading = false,
    this.isEnabled = true,
    this.size = AppButtonSize.large,
    this.variant = AppButtonVariant.elevated,
    this.shape = AppButtonShape.capsule,
    this.color,
    this.gradient,
    this.tooltip,
    this.focusNode,
    this.autofocus = false,
    this.clipBehavior = Clip.none,
    this.style,
    this.expand = false,
    this.expandHeight = false,
  }) : assert(
         label != null || icon != null || leading != null || trailing != null,
         'At least a label, icon, leading, or trailing icon must be provided.',
       );

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Resolve state ONCE — reused everywhere below.
    final isInteractive = isEnabled && !isLoading && onPressed != null;
    final borderRadius = _borderRadius;
    final fgColor = _foregroundColor(colorScheme, isInteractive);
    final bgColor = _backgroundColor(colorScheme, isInteractive);
    final borderColor = _borderColor(colorScheme, isInteractive);
    final isGradientActive = _isGradientActive && isInteractive;

    final content = _ButtonContent(
      label: label,
      leading: leading,
      trailing: trailing,
      icon: icon,
      variant: variant,
      isLoading: isLoading,
      iconSize: _iconSize,
      spacing: _spacing,
      foreground: fgColor,
      textStyle: _textStyle(theme.textTheme)?.copyWith(color: fgColor),
      loaderFallbackColor: colorScheme.primary,
    );

    final button = Material(
      color: Colors.transparent,
      elevation: 0,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          color: isGradientActive ? null : bgColor,
          gradient: isGradientActive ? gradient : null,
          border: borderColor != null
              ? Border.all(color: borderColor, width: 1.0)
              : null,
          borderRadius: borderRadius,
        ),
        child: InkWell(
          onTap: isInteractive ? onPressed : null,
          focusNode: focusNode,
          autofocus: autofocus,
          borderRadius: borderRadius,
          splashColor: fgColor.withValues(alpha: 0.12),
          highlightColor: fgColor.withValues(alpha: 0.06),
          child: Container(
            height: expandHeight ? null : _height,
            padding: _padding,
            constraints: _constraints,
            alignment: Alignment.center,
            child: content,
          ),
        ),
      ),
    );

    // Elevated shadow wrapper — avoids blur artifacts under translucent ink.
    final withShadow = variant == AppButtonVariant.elevated && isInteractive
        ? _wrapWithShadow(button, borderRadius, theme, colorScheme)
        : button;

    return _applyWrappers(withShadow);
  }

  // ── Wrappers ──────────────────────────────────────────────────────────────
  Widget _wrapWithShadow(
    Widget child,
    BorderRadius radius,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final shadowColor =
        color ??
        (gradient is LinearGradient && gradient!.colors.isNotEmpty
            ? gradient!.colors.first
            : colorScheme.primary);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 5),
            spreadRadius: -2,
          ),
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.15),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _applyWrappers(Widget child) {
    if (tooltip != null) {
      child = Tooltip(message: tooltip!, child: child);
    }
    if (expand || expandHeight) {
      child = SizedBox(
        width: expand ? double.infinity : null,
        height: expandHeight ? double.infinity : null,
        child: child,
      );
    }
    return child;
  }

  // ── Color resolution ──────────────────────────────────────────────────────
  Color _foregroundColor(ColorScheme cs, bool isInteractive) {
    if (!isInteractive) return cs.onSurface.withValues(alpha: 0.38);
    final base = color ?? cs.primary;
    return switch (variant) {
      AppButtonVariant.filled || AppButtonVariant.elevated =>
        base.computeLuminance() > 0.5 ? Colors.black : Colors.white,
      AppButtonVariant.outlined ||
      AppButtonVariant.text ||
      AppButtonVariant.icon => base,
    };
  }

  Color? _backgroundColor(ColorScheme cs, bool isInteractive) {
    if (!isInteractive) {
      return switch (variant) {
        AppButtonVariant.text || AppButtonVariant.icon => Colors.transparent,
        AppButtonVariant.outlined => cs.surface,
        _ => Color.alphaBlend(cs.onSurface.withValues(alpha: 0.12), cs.surface),
      };
    }
    return switch (variant) {
      AppButtonVariant.filled ||
      AppButtonVariant.elevated => color ?? cs.primary,
      AppButtonVariant.outlined => cs.surface,
      AppButtonVariant.text || AppButtonVariant.icon => Colors.transparent,
    };
  }

  Color? _borderColor(ColorScheme cs, bool isInteractive) {
    if (variant != AppButtonVariant.outlined) return null;
    if (!isInteractive) return cs.onSurface.withValues(alpha: 0.12);
    return color ?? cs.primary;
  }

  bool get _isGradientActive =>
      gradient != null &&
      color == null &&
      (variant == AppButtonVariant.filled ||
          variant == AppButtonVariant.elevated);

  // ── Size resolution ───────────────────────────────────────────────────────
  double get _height => switch (size) {
    AppButtonSize.small => 32.0,
    AppButtonSize.medium => 40.0,
    AppButtonSize.large => 48.0,
  };

  double get _iconButtonSize => _height;

  double get _iconSize => switch (size) {
    AppButtonSize.small => AppIconSize.xs,
    AppButtonSize.medium => AppIconSize.sm,
    AppButtonSize.large => AppIconSize.md,
  };

  double get _spacing => switch (size) {
    AppButtonSize.small => AppSpacing.xs,
    AppButtonSize.medium || AppButtonSize.large => AppSpacing.sm,
  };

  EdgeInsetsGeometry get _padding {
    if (variant == AppButtonVariant.icon) return EdgeInsets.zero;
    return switch (size) {
      AppButtonSize.small => const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
      ),
      AppButtonSize.medium => const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
      ),
      AppButtonSize.large => const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
      ),
    };
  }

  BorderRadius get _borderRadius => shape == AppButtonShape.capsule
      ? BorderRadius.circular(9999)
      : AppRadius.md;

  BoxConstraints get _constraints => variant == AppButtonVariant.icon
      ? BoxConstraints.tight(Size(_iconButtonSize, _iconButtonSize))
      : const BoxConstraints();

  TextStyle? _textStyle(TextTheme textTheme) => switch (size) {
    AppButtonSize.small || AppButtonSize.medium =>
      textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
    AppButtonSize.large => textTheme.labelLarge,
  };
}

// ─────────────────────────────────────────────────────────────────────────────
// Private content widget
// ─────────────────────────────────────────────────────────────────────────────

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.leading,
    required this.trailing,
    required this.icon,
    required this.variant,
    required this.isLoading,
    required this.iconSize,
    required this.spacing,
    required this.foreground,
    required this.textStyle,
    required this.loaderFallbackColor,
  });

  final String? label;
  final IconData? leading;
  final IconData? trailing;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool isLoading;
  final double iconSize;
  final double spacing;
  final Color foreground;
  final TextStyle? textStyle;
  final Color loaderFallbackColor;

  @override
  Widget build(BuildContext context) {
    final content = variant == AppButtonVariant.icon
        ? _buildIconOnly()
        : _buildLabeled();

    if (!isLoading) return content;

    return Stack(
      alignment: Alignment.center,
      children: [
        Opacity(opacity: 0, child: content),
        _ButtonLoader(size: iconSize, color: foreground),
      ],
    );
  }

  Widget _buildIconOnly() => Icon(
    icon ?? leading ?? trailing ?? Icons.error,
    size: iconSize,
    color: foreground,
  );

  Widget _buildLabeled() {
    // Icon-only fallback (icon given but no label and not `icon` variant).
    if (icon != null && label == null) {
      return Icon(icon, size: iconSize, color: foreground);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[
          Icon(leading, size: iconSize, color: foreground),
          SizedBox(width: spacing),
        ],
        if (label != null)
          Flexible(
            child: Text(
              label!,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: textStyle,
            ),
          ),
        if (trailing != null) ...[
          SizedBox(width: spacing),
          Icon(trailing, size: iconSize, color: foreground),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Private loader widget
// ─────────────────────────────────────────────────────────────────────────────

class _ButtonLoader extends StatelessWidget {
  const _ButtonLoader({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2.0,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}
