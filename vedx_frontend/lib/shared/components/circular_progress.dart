import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:vedx_frontend/shared/components/text.dart';

enum AppCircularProgressVariant { determinate, indeterminate }

class AppCircularProgress extends StatelessWidget {
  const AppCircularProgress({
    super.key,
    this.value = 0.0,
    this.variant = AppCircularProgressVariant.determinate,
    this.size = 44,
    this.strokeWidth = 5,
    this.showPercentage = true,
    this.label,
    this.color,
    this.semanticsLabel,
    this.animation = true,
    this.animationDuration = 1000,
    this.background = false,
  });

  /// Progress value (0.0 - 1.0)
  final double value;

  final AppCircularProgressVariant variant;

  /// Diameter of the indicator
  final double size;

  /// Thickness of the progress arc
  final double strokeWidth;

  /// Show percentage in center
  final bool showPercentage;

  /// Label below indicator
  final String? label;

  final Color? color;
  final String? semanticsLabel;

  final bool animation;
  final int animationDuration;
  final bool background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final progress = value.clamp(0.0, 1.0);

    final progressColor = color ?? theme.colorScheme.primary;

    if (variant == AppCircularProgressVariant.indeterminate) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: strokeWidth,
              color: progressColor,
              backgroundColor: progressColor.withValues(alpha: 0.1),
              strokeCap: StrokeCap.round,
              semanticsLabel: semanticsLabel,
            ),
          ),
          if (label != null) ...[
            SizedBox(height: size * 0.18),
            Text(
              label!,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      );
    }

    return Container(
      padding: background
          ? const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12)
          : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: background
            ? progressColor.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: background ? BorderRadius.circular(16) : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularPercentIndicator(
            radius: size / 2,
            lineWidth: strokeWidth,
            percent: progress,
            animation: animation,
            animationDuration: animationDuration,
            animateFromLastPercent: true,
            circularStrokeCap: CircularStrokeCap.round,
            progressColor: progressColor,
            backgroundColor: progressColor.withValues(alpha: 0.1),
            center: showPercentage
                ? Text(
                    '${(progress * 100).round()}%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: size * 0.22,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : null,
          ),
          if (label != null) ...[
            SizedBox(height: size * 0.12),
            AppText.labelLarge(
              label!,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
