import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/utils/app_logger.dart';
import 'package:vedx_frontend/shared/utils/navigation_utils.dart';

class AppSnackBar {
  static void show(
    String description, {
    String title = 'Notification',
    Color? color,
    IconData? icon,
    bool isFilled = true,
    Duration duration = const Duration(seconds: 4),
  }) {
    final context = NavigationUtils.globalContext!;
    final messenger = ScaffoldMessenger.of(context);

    final resolvedColor = color ?? AppColors.info(context);
    final resolvedIcon = icon ?? Icons.info_rounded;

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: duration,
        dismissDirection: DismissDirection.horizontal,
        content: _SnackBarAlert(
          title: title,
          description: description,
          color: resolvedColor,
          icon: resolvedIcon,
          isFilled: isFilled,
          onClose: messenger.hideCurrentSnackBar,
        ),
      ),
    );
  }

  static void showSuccess(String message, {String title = 'Success'}) {
    show(
      message,
      title: title,
      color: AppColors.success(NavigationUtils.globalContext!),
      icon: Icons.check_rounded,
    );
  }

  static void showError(String message, {String title = 'Error'}) {
    AppLogger.error(message);

    show(
      message,
      title: title,
      color: AppColors.error(NavigationUtils.globalContext!),
      icon: Icons.error_outline_rounded,
    );
  }

  static void showWarning(String message, {String title = 'Warning'}) {
    show(
      message,
      title: title,
      color: AppColors.warning(NavigationUtils.globalContext!),
      icon: Icons.warning_amber_rounded,
    );
  }

  static void showInfo(String message, {String title = 'Info'}) {
    show(
      message,
      title: title,
      color: AppColors.info(NavigationUtils.globalContext!),
      icon: Icons.info_outline_rounded,
    );
  }

  static void showToast(String message, {Color? color, IconData? icon}) {
    show(message, title: '', color: color, icon: icon);
  }
}

class _SnackBarAlert extends StatelessWidget {
  const _SnackBarAlert({
    required this.title,
    required this.description,
    required this.color,
    required this.icon,
    required this.isFilled,
    required this.onClose,
  });

  final String title;
  final String description;
  final Color color;
  final IconData icon;
  final bool isFilled;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final surfaceColor = AppColors.surface(context);

    final backgroundColor = isFilled
        ? color
        : Color.alphaBlend(color.withValues(alpha: 0.07), surfaceColor);

    final titleColor = isFilled
        ? AppColors.white
        : AppColors.onSurface(context);

    final descriptionColor = isFilled
        ? AppColors.white.withValues(alpha: 0.88)
        : AppColors.onSurfaceVariant(context);

    final iconColor = isFilled ? AppColors.white : color;

    final iconBackground = isFilled
        ? AppColors.white.withValues(alpha: 0.15)
        : color.withValues(alpha: 0.10);

    final closeBackground = isFilled
        ? AppColors.white.withValues(alpha: 0.10)
        : color.withValues(alpha: 0.08);

    final closeColor = isFilled
        ? AppColors.white.withValues(alpha: 0.85)
        : AppColors.onSurfaceVariant(context);

    return Semantics(
      liveRegion: true,
      label: [
        if (title.isNotEmpty) title,
        if (description.isNotEmpty) description,
      ].join('. '),
      child: Container(
        constraints: const BoxConstraints(minHeight: 64, maxWidth: 600),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: AppRadius.lg,
          border: isFilled
              ? null
              : Border.all(color: color.withValues(alpha: 0.28), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 20,
              spreadRadius: 0,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status accent
              Container(
                width: 4,
                color: isFilled
                    ? AppColors.white.withValues(alpha: 0.25)
                    : color,
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Status icon
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: iconBackground,
                          borderRadius: AppRadius.md,
                        ),
                        alignment: Alignment.center,
                        child: Icon(icon, size: 20, color: iconColor),
                      ),

                      const SizedBox(width: 12),

                      // Content
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (title.isNotEmpty)
                              AppText.titleSmall(
                                title,
                                color: titleColor,
                                fontWeight: FontWeight.w700,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),

                            if (description.isNotEmpty) ...[
                              if (title.isNotEmpty) const SizedBox(height: 2),
                              AppText.bodyMedium(
                                description,
                                color: descriptionColor,
                                fontWeight: FontWeight.w500,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(width: 4),

                      // Close button
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onClose,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: closeBackground,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: closeColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
