import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';

class AppCheckbox extends StatefulWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final FormFieldSetter<bool>? onSaved;
  final FormFieldValidator<bool>? validator;
  final AutovalidateMode autoValidateMode;
  final String? label;
  final String? helperText;
  final bool enabled;
  final bool indeterminate;
  final double? size;
  final Color? color;
  final FocusNode? focusNode;

  const AppCheckbox({
    super.key,
    this.value = false,
    this.onChanged,
    this.onSaved,
    this.validator,
    this.autoValidateMode = AutovalidateMode.onUserInteraction,
    this.label,
    this.helperText,
    this.enabled = true,
    this.indeterminate = false,
    this.size,
    this.color,
    this.focusNode,
  });

  @override
  State<AppCheckbox> createState() => _AppCheckboxState();
}

class _AppCheckboxState extends State<AppCheckbox> {
  final GlobalKey<FormFieldState<bool>> _formFieldKey =
      GlobalKey<FormFieldState<bool>>();

  @override
  void didUpdateWidget(covariant AppCheckbox oldWidget) {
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
      autovalidateMode: widget.autoValidateMode,
      builder: (FormFieldState<bool> state) {
        final currentValue = state.value ?? false;
        final hasError = state.hasError;
        final errorText = state.errorText;

        return _AppCheckboxWidget(
          value: currentValue,
          onChanged: widget.enabled
              ? (v) {
                  state.didChange(v);
                  widget.onChanged?.call(v);
                }
              : null,
          label: widget.label,
          helperText: widget.helperText,
          enabled: widget.enabled,
          indeterminate: widget.indeterminate,
          hasError: hasError,
          errorText: errorText,
          size: widget.size,
          color: widget.color,
          focusNode: widget.focusNode,
        );
      },
    );
  }
}

class _AppCheckboxWidget extends StatelessWidget {
  const _AppCheckboxWidget({
    required this.value,
    required this.onChanged,
    this.label,
    this.helperText,
    this.enabled = true,
    this.indeterminate = false,
    this.hasError = false,
    this.errorText,
    this.size,
    this.color,
    this.focusNode,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? helperText;
  final bool enabled;
  final bool indeterminate;
  final bool hasError;
  final String? errorText;
  final double? size;
  final Color? color;
  final FocusNode? focusNode;

  bool get _enabled => enabled && onChanged != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget checkbox = IgnorePointer(
      child: Checkbox(
        value: indeterminate ? null : value,
        tristate: indeterminate,
        onChanged: _enabled ? (val) => onChanged?.call(val ?? false) : null,
        activeColor: color ?? AppColors.primary(context),
        checkColor: AppColors.onPrimary(context),
        side: hasError
            ? BorderSide(color: theme.colorScheme.error, width: 2.0)
            : BorderSide(
                color: _enabled
                    ? (value || indeterminate
                          ? Colors.transparent
                          : AppColors.outline(context))
                    : AppColors.outline(context).withValues(alpha: 0.5),
                width: 2,
              ),
      ),
    );

    if (size != null) {
      checkbox = SizedBox(width: size, height: size, child: checkbox);
    }

    if (label == null && helperText == null) {
      return checkbox;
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

    return Semantics(
      label: label ?? 'Checkbox',
      checked: indeterminate ? null : value,
      enabled: enabled,
      child: InkWell(
        focusNode: focusNode,
        onTap: _enabled ? () => onChanged?.call(!value) : null,
        borderRadius: AppRadius.md,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              checkbox,
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (label != null) Text(label!, style: labelStyle),
                    if (helperText != null) ...[
                      const SizedBox(height: 2),
                      Text(helperText!, style: helperStyle),
                    ],
                    if (errorText != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        errorText!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
