import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/theme/presentation/controllers/theme_controller.dart';
import 'package:vedx_frontend/shared/widgets/glass.dart';
import 'package:vedx_frontend/shared/widgets/pattern_background.dart';

// ---------------------------------------------------------------------------
// Enums
// ---------------------------------------------------------------------------

enum IllustrationAlignment { top, center, bottom }

// ---------------------------------------------------------------------------
// AppAppBar
// ---------------------------------------------------------------------------

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  // Content
  final String? title;
  final Widget? titleWidget;
  final String? subtitle;

  // Styling
  final Color? backgroundColor;
  final double? elevation;
  final double titleSpacing;

  // Leading / Actions
  final Widget? leading;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onLeadingIconPressed;

  // Layout
  final bool? centerTitle;
  final double height;
  final TabBar? bottom;
  final bool showThemeToggle;

  // Sliver / Collapsible header
  final bool isSliver;
  final PatternType pattern;
  final Widget? illustration;
  final IllustrationAlignment illustrationAlignment;
  final double? expandedHeight;
  final double? extraExpandedSpace;

  const AppAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.backgroundColor,
    this.leading,
    this.actions,
    this.showBackButton = true,
    this.centerTitle,
    this.titleSpacing = 0,
    this.elevation,
    this.onLeadingIconPressed,
    this.height = kToolbarHeight,
    this.bottom,
    this.showThemeToggle = true,
    this.isSliver = false,
    this.pattern = PatternType.starField,
    this.illustration,
    this.illustrationAlignment = IllustrationAlignment.bottom,
    this.expandedHeight,
    this.extraExpandedSpace,
  }) : assert(
         title != null || titleWidget != null,
         'Either title or titleWidget must be provided',
       );

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return isSliver ? _buildSliverAppBar(context) : _buildAppBar(context);
  }

  // -------------------------------------------------------------------------
  // Standard AppBar
  // -------------------------------------------------------------------------

  Widget _buildAppBar(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      backgroundColor: backgroundColor,
      elevation: elevation,
      centerTitle: centerTitle,
      titleSpacing: titleSpacing,
      leading: _buildStandardLeading(context, theme),
      title: titleWidget ?? _buildDefaultTitle(theme),
      actions: _buildStandardActions(),
      bottom: bottom,
    );
  }

  Widget? _buildStandardLeading(BuildContext context, ThemeData theme) {
    if (leading != null) return leading;
    if (!showBackButton) return null;

    return GestureDetector(
      onTap: onLeadingIconPressed ?? () => Navigator.of(context).pop(),
      child: Icon(
        Icons.arrow_back_rounded,
        size: AppIconSize.md,
        color: theme.appBarTheme.foregroundColor,
      ),
    );
  }

  Widget _buildDefaultTitle(ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centerTitle == true
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(title!),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(subtitle!, style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }

  List<Widget> _buildStandardActions() {
    return [if (showThemeToggle) const _ThemeToggleButton(), ...?actions];
  }

  // -------------------------------------------------------------------------
  // Sliver AppBar — Enhanced
  // -------------------------------------------------------------------------

  Widget _buildSliverAppBar(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final resolvedHeight = _resolveExpandedHeight(context);

    return SliverAppBar(
      pinned: true,
      stretch: true,
      expandedHeight: resolvedHeight,
      backgroundColor: backgroundColor ?? colors.primary,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      leading: _buildSliverLeading(context),
      actions: _buildSliverActions(),
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final metrics = _FlexibleSpaceMetrics.fromContext(
            context,
            constraints.maxHeight,
          );

          return FlexibleSpaceBar(
            stretchModes: const [
              StretchMode.zoomBackground,
              StretchMode.fadeTitle,
            ],
            collapseMode: CollapseMode.parallax,
            titlePadding: EdgeInsetsDirectional.only(
              start: _resolveTitleStartPadding(metrics.progress),
              end: 20,
              bottom: 16,
            ),
            expandedTitleScale: 1.5,
            title:
                titleWidget ??
                _SliverTitle(
                  title: title ?? '',
                  subtitle: subtitle,
                  progress: metrics.progress,
                ),
            background: _buildSliverBackground(context, metrics.progress),
          );
        },
      ),
    );
  }

  Widget? _buildSliverLeading(BuildContext context) {
    if (leading != null) return leading;
    if (!showBackButton) return null;

    return Center(
      child: _GlassIconButton(
        icon: Icons.arrow_back_rounded,
        onTap: () {
          HapticFeedback.lightImpact();
          (onLeadingIconPressed ?? () => Navigator.maybePop(context))();
        },
      ),
    );
  }

  /// Sliver-mode actions: theme toggle (glass) + user-supplied actions.
  List<Widget>? _buildSliverActions() {
    final widgets = <Widget>[];

    if (showThemeToggle) {
      widgets.add(const _SliverThemeToggleButton());
    }

    if (actions != null && actions!.isNotEmpty) {
      widgets.addAll(
        actions!.map(
          (a) => Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: Center(child: a),
          ),
        ),
      );
    }

    if (widgets.isEmpty) return null;

    // Right-side padding so the last item isn't glued to the edge.
    return [...widgets, const SizedBox(width: AppSpacing.sm)];
  }

  Widget _buildSliverBackground(BuildContext context, double progress) {
    final colors = Theme.of(context).colorScheme;
    final (top, bottom) = _resolveIllustrationVerticalBounds();
    final effectiveBgColor = backgroundColor ?? colors.primary;

    return ColoredBox(
      color: effectiveBgColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Base pattern layer positioned to fill the background
          Positioned.fill(
            child: AppPatternBackground(
              pattern: pattern,
              color: Colors.white.withValues(alpha: 0.2),
              child: const SizedBox.expand(),
            ),
          ),

          // Illustration
          if (illustration != null)
            Positioned(
              right: 16,
              top: top,
              bottom: bottom,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: progress,
                  child: Transform.scale(
                    scale: 0.85 + (0.15 * progress),
                    child: illustration,
                  ),
                ),
              ),
            ),

          // Bottom fade to blend with content
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 40,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.1 * (1 - progress)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  double _resolveExpandedHeight(BuildContext context) {
    if (expandedHeight != null) return expandedHeight!;

    final theme = Theme.of(context);
    final textScaler = MediaQuery.textScalerOf(context);

    // Toolbar
    double total = kToolbarHeight;

    // Title
    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final titleHeight = (titleStyle?.fontSize ?? 16) * 1.3;
    total += textScaler.scale(titleHeight);

    // Subtitle (up to 2 lines)
    if (subtitle != null && subtitle!.isNotEmpty) {
      total += AppSpacing.xxs;
      final subtitleStyle = theme.textTheme.bodySmall;
      final subtitleHeight = (subtitleStyle?.fontSize ?? 12) * 1.3 * 2;
      total += textScaler.scale(subtitleHeight);
    }

    // Bottom padding + background art
    total += AppSpacing.md;
    total += extraExpandedSpace ?? 40;

    return total.clamp(kToolbarHeight, double.infinity);
  }

  double _resolveTitleStartPadding(double progress) {
    final hasLeading = showBackButton || leading != null;
    return hasLeading ? (72.0 - (52.0 * progress)) : 20.0;
  }

  (double?, double?) _resolveIllustrationVerticalBounds() {
    switch (illustrationAlignment) {
      case IllustrationAlignment.top:
        return (8.0, null);
      case IllustrationAlignment.bottom:
        return (null, 30.0);
      case IllustrationAlignment.center:
        return (0.0, 0.0);
    }
  }
}

// ---------------------------------------------------------------------------
// FlexibleSpace Metrics
// ---------------------------------------------------------------------------

class _FlexibleSpaceMetrics {
  final double progress;

  const _FlexibleSpaceMetrics._({required this.progress});

  factory _FlexibleSpaceMetrics.fromContext(
    BuildContext context,
    double fallbackMax,
  ) {
    final settings = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();

    final min = settings?.minExtent ?? kToolbarHeight;
    final max = settings?.maxExtent ?? fallbackMax;
    final current = settings?.currentExtent ?? max;

    final range = (max - min).abs();
    final progress = range == 0
        ? 1.0
        : ((current - min) / range).clamp(0.0, 1.0);

    return _FlexibleSpaceMetrics._(progress: progress);
  }
}

// ---------------------------------------------------------------------------
// Reusable Glass Icon Button
// ---------------------------------------------------------------------------

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    this.onTap,
    this.size = 20,
    this.padding = const EdgeInsets.all(AppSpacing.sm + 2),
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        padding: padding,
        child: Icon(icon, color: Colors.white, size: size),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Standard Theme Toggle Button
// ---------------------------------------------------------------------------

class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton();

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController.instance;

    return Obx(() {
      final isDark = themeController.isDarkMode;

      return IconButton(
        tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
        onPressed: () {
          themeController.changeThemeMode(
            isDark ? ThemeMode.light : ThemeMode.dark,
          );
        },
        icon: Icon(
          isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
          color: AppColors.primary(context),
          size: AppIconSize.md,
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Sliver Theme Toggle Button (glass style, matches back button)
// ---------------------------------------------------------------------------

class _SliverThemeToggleButton extends StatelessWidget {
  const _SliverThemeToggleButton();

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController.instance;

    return Obx(() {
      final isDark = themeController.isDarkMode;

      return Padding(
        padding: const EdgeInsets.only(right: AppSpacing.sm),
        child: Center(
          child: _GlassIconButton(
            icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
            size: 20,
            padding: const EdgeInsets.all(AppSpacing.sm),
            onTap: () {
              HapticFeedback.lightImpact();
              themeController.changeThemeMode(
                isDark ? ThemeMode.light : ThemeMode.dark,
              );
            },
          ),
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Enhanced Sliver Title with Smooth Transitions
// ---------------------------------------------------------------------------

class _SliverTitle extends StatelessWidget {
  const _SliverTitle({
    required this.title,
    this.subtitle,
    required this.progress,
  });

  final String title;
  final String? subtitle;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Interpolate font weight for a subtle "settling" effect
    final titleFontWeight = FontWeight.lerp(
      FontWeight.w600,
      FontWeight.w800,
      progress,
    )!;

    // Interpolate letter spacing
    final letterSpacing = -0.5 + (0.5 * progress);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title with subtle shadow
        Text(
          title,
          textAlign: TextAlign.left,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: titleFontWeight,
            letterSpacing: letterSpacing,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.2 * progress),
                offset: const Offset(0, 1),
                blurRadius: 4,
              ),
            ],
          ),
        ),

        // Animated subtitle
        if (subtitle != null)
          ClipRect(
            child: Align(
              alignment: Alignment.topLeft,
              heightFactor: Curves.easeOutCubic.transform(progress),
              child: Opacity(
                opacity: Curves.easeOutCubic.transform(progress),
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Accent line
                      Container(
                        width: 2,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          subtitle!,
                          textAlign: TextAlign.left,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 9,
                            height: 1.2,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
