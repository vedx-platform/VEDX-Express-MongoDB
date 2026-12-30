import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/durations.dart';

enum AppProgressBarVariant { determinate, indeterminate }

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    this.value = 0.0,
    this.variant = AppProgressBarVariant.determinate,
    this.height = 8,
    this.radius,
    this.showLabel = false,
    this.labelText,
    this.showPercentage = false,
    this.color,
    this.gradient,
    this.animated = true,
    this.animationDuration,
  });

  /// 0.0 to 1.0 (only for determinate)
  final double value;

  final AppProgressBarVariant variant;

  /// Bar height
  final double height;

  /// If null -> height/2
  final double? radius;

  /// Show label above progress bar
  final bool showLabel;
  final String? labelText;

  /// Show percentage at right side
  final bool showPercentage;

  /// Override active progress color (ignored if gradient is set)
  final Color? color;

  /// Gradient fill for progress
  final Gradient? gradient;

  /// Smooth fill animation
  final bool animated;
  final Duration? animationDuration;

  double get _safeValue => value.clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progressTheme = theme.progressIndicatorTheme;

    final r = radius ?? height / 2;
    final activeColor =
        color ?? progressTheme.color ?? theme.colorScheme.primary;

    final percent = (_safeValue * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel || showPercentage) ...[
          Row(
            children: [
              if (showLabel)
                Expanded(
                  child: Text(
                    labelText ?? "Progress",
                    style: theme.textTheme.labelLarge,
                  ),
                ),
              if (showPercentage &&
                  variant == AppProgressBarVariant.determinate)
                Text("$percent%", style: theme.textTheme.bodyMedium),
            ],
          ),
          const SizedBox(height: 8),
        ],

        ClipRRect(
          borderRadius: BorderRadius.circular(r),
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                // TRACK
                Positioned.fill(
                  child: Container(color: activeColor.withValues(alpha: 0.12)),
                ),

                // DETERMINATE (fill)
                if (variant == AppProgressBarVariant.determinate)
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AnimatedContainer(
                        duration: animationDuration ?? AppDurations.fast,
                        curve: Curves.easeOut,
                        child: FractionallySizedBox(
                          widthFactor: _safeValue,
                          alignment: Alignment.centerLeft,
                          child: Container(
                            decoration: BoxDecoration(
                              color: gradient == null ? activeColor : null,
                              gradient: gradient,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // INDETERMINATE
                if (variant == AppProgressBarVariant.indeterminate)
                  _IndeterminateBar(
                    height: height,
                    radius: r,
                    color: activeColor,
                    gradient: gradient,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _IndeterminateBar extends StatefulWidget {
  const _IndeterminateBar({
    required this.height,
    required this.radius,
    required this.color,
    this.gradient,
  });

  final double height;
  final double radius;
  final Color color;
  final Gradient? gradient;

  @override
  State<_IndeterminateBar> createState() => _IndeterminateBarState();
}

class _IndeterminateBarState extends State<_IndeterminateBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) {
        final t = _controller.value;
        const barWidth = 0.35;
        final left = (t * (1 + barWidth)) - barWidth;

        return Stack(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: barWidth,
                alignment: Alignment.centerLeft,
                child: Transform.translate(
                  offset: Offset(left * MediaQuery.sizeOf(context).width, 0),
                  child: Container(
                    height: widget.height,
                    decoration: BoxDecoration(
                      color: widget.gradient == null ? widget.color : null,
                      gradient: widget.gradient,
                      borderRadius: BorderRadius.circular(widget.radius),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
