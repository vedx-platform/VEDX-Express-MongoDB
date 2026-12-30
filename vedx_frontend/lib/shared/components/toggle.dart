import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

class AppToggle extends StatefulWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final FormFieldSetter<bool>? onSaved;
  final FormFieldValidator<bool>? validator;
  final AutovalidateMode autovalidateMode;
  final String? label;
  final String? helperText;
  final IconData? icon;
  final bool enabled;
  final bool isLoading;
  final Color? color;
  final FocusNode? focusNode;

  const AppToggle({
    super.key,
    this.value = false,
    this.onChanged,
    this.onSaved,
    this.validator,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.label,
    this.helperText,
    this.icon,
    this.enabled = true,
    this.isLoading = false,
    this.color,
    this.focusNode,
  });

  @override
  State<AppToggle> createState() => _AppToggleState();
}

class _AppToggleState extends State<AppToggle> {
  final GlobalKey<FormFieldState<bool>> _formFieldKey = GlobalKey<FormFieldState<bool>>();

  @override
  void didUpdateWidget(covariant AppToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _formFieldKey.currentState?.didChange(widget.value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<bool>(
      key: _formFieldKey,
      initialValue: widget.value,
      onSaved: widget.onSaved,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      builder: (FormFieldState<bool> state) {
        final currentValue = state.value ?? false;
        final hasError = state.hasError;
        final errorText = state.errorText;

        return _AppToggleWidget(
          value: currentValue,
          onChanged: widget.enabled && !widget.isLoading
              ? (v) {
                  state.didChange(v);
                  widget.onChanged?.call(v);
                }
              : null,
          label: widget.label,
          helperText: widget.helperText,
          icon: widget.icon,
          enabled: widget.enabled,
          hasError: hasError,
          errorText: errorText,
          isLoading: widget.isLoading,
          color: widget.color,
          focusNode: widget.focusNode,
        );
      },
    );
  }
}

class _AppToggleWidget extends StatelessWidget {
  const _AppToggleWidget({
    required this.value,
    required this.onChanged,
    this.label,
    this.helperText,
    this.icon,
    this.enabled = true,
    this.hasError = false,
    this.errorText,
    this.isLoading = false,
    this.color,
    this.focusNode,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? helperText;
  final IconData? icon;
  final bool enabled;
  final bool hasError;
  final String? errorText;
  final bool isLoading;
  final Color? color;
  final FocusNode? focusNode;

  bool get _enabled => enabled && onChanged != null && !isLoading;

  Widget _buildIcon(BuildContext context) {
    final theme = Theme.of(context);
    final displayIcon = icon ?? Icons.settings_rounded;
    final activeColor = color ?? theme.colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: activeColor.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      padding: const EdgeInsets.all(AppSpacing.sm - 2),
      margin: const EdgeInsets.only(right: AppSpacing.md),
      child: Icon(displayIcon, size: AppIconSize.sm, color: activeColor),
    );
  }

  Widget _buildText(BuildContext context) {
    final theme = Theme.of(context);
    if (label == null && helperText == null) {
      return const SizedBox.shrink();
    }

    final labelStyle = !_enabled
        ? theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.38),
          )
        : theme.textTheme.labelLarge;

    final helperStyle = hasError
        ? theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)
        : (!_enabled
              ? theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.38),
                )
              : theme.textTheme.bodySmall);

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) Text(label!, style: labelStyle),
          if (helperText != null) ...[
            const SizedBox(height: 2),
            Text(helperText!, style: helperStyle),
          ],
        ],
      ),
    );
  }

  Widget _buildToggle(BuildContext context) {
    return IgnorePointer(
      child: Switch(
        value: value,
        onChanged: _enabled ? onChanged : null,
        activeThumbColor: color ?? AppColors.primary(context),
        activeTrackColor: (color ?? AppColors.primary(context)).withValues(alpha: 0.2),
        thumbIcon: isLoading
            ? WidgetStateProperty.all(const Icon(Icons.refresh_rounded, size: 12))
            : null,
        inactiveThumbColor: AppColors.outline(context),
        inactiveTrackColor: AppColors.surfaceContainer(context),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.transparent;
          }
          return AppColors.outline(context);
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: label ?? 'Toggle',
      toggled: value,
      enabled: enabled,
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: InkWell(
            focusNode: focusNode,
            borderRadius: AppRadius.md,
            onTap: _enabled ? () => onChanged?.call(!value) : null,
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.xxs,
                horizontal: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                borderRadius: AppRadius.md,
                border: Border.all(
                  color: hasError
                      ? theme.colorScheme.error
                      : theme.colorScheme.outlineVariant,
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _buildIcon(context),
                      _buildText(context),
                      if (label != null || helperText != null)
                        const SizedBox(width: AppSpacing.md),
                      _buildToggle(context),
                    ],
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        errorText!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
