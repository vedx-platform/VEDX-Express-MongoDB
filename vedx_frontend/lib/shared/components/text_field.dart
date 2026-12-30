import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/shared/components/input_field.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,

    this.label,
    this.helperText,
    this.errorText,
    this.helper,
    this.hintText,

    // States
    this.isRequired = false,
    this.isLoading = false,

    // Icons
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconPressed,

    // Behavior
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.nextFocusNode,

    // Content constraints
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.showCounter = false,
    this.validator,
    this.onSaved,

    // Customization
    this.contentPadding,
    this.iconSize = AppIconSize.sm,
    this.autoValidateMode = AutovalidateMode.onUserInteraction,
    this.hasClearIcon = false,
    this.hasBottomMargin = true,
    this.inputFormatters,
    this.suffixIconColor,
    this.isFilled = false,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final FocusNode? nextFocusNode;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  final String? label;
  final String? helperText;
  final String? errorText;
  final Widget? helper;
  final String? hintText;

  final bool isRequired;
  final bool isLoading;

  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final VoidCallback? onSuffixIconPressed;
  final Color? suffixIconColor;

  final bool enabled;
  final bool readOnly;
  final bool obscureText;

  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool autofocus;
  final TextCapitalization textCapitalization;
  final bool showCounter;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final AutovalidateMode autoValidateMode;

  final EdgeInsetsGeometry? contentPadding;
  final double iconSize;
  final bool hasClearIcon;
  final bool hasBottomMargin;
  final List<TextInputFormatter>? inputFormatters;

  /// When [false], removes the background fill from the input, overriding the
  /// global theme. The border and all other styles are preserved.
  final bool isFilled;

  bool get _effectiveEnabled => enabled && !isLoading;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  TextEditingController? _internalController;
  Timer? _debounce;
  bool _isTextEmpty = true;

  bool get _effectiveEnabled => widget._effectiveEnabled;
  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController(
        text: widget.initialValue ?? '',
      );
    }

    if (widget.hasClearIcon) {
      _isTextEmpty = _effectiveController.text.isEmpty;
      _effectiveController.addListener(_onTextChanged);
    }
  }

  void _onTextChanged() {
    final isEmpty = _effectiveController.text.isEmpty;
    if (_isTextEmpty != isEmpty) {
      setState(() {
        _isTextEmpty = isEmpty;
      });
    }
  }

  void _flushDebounce() {
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
      widget.onChanged?.call(_effectiveController.text);
    }
  }

  void _handleChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      widget.onChanged?.call(value);
    });
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      if (oldWidget.hasClearIcon) {
        (oldWidget.controller ?? _internalController)?.removeListener(
          _onTextChanged,
        );
      }

      if (widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      } else {
        _internalController ??= TextEditingController(
          text: widget.initialValue ?? '',
        );
      }

      if (widget.hasClearIcon) {
        _isTextEmpty = _effectiveController.text.isEmpty;
        _effectiveController.addListener(_onTextChanged);
      }
    } else {
      if (oldWidget.hasClearIcon != widget.hasClearIcon) {
        if (widget.hasClearIcon) {
          _effectiveController.addListener(_onTextChanged);
        } else {
          _effectiveController.removeListener(_onTextChanged);
        }
      }

      if (widget.controller == null &&
          widget.initialValue != oldWidget.initialValue) {
        final newValue = widget.initialValue ?? '';
        if (_effectiveController.text != newValue) {
          _effectiveController.text = newValue;
        }
      }
    }
  }

  @override
  void dispose() {
    if (widget.hasClearIcon) {
      _effectiveController.removeListener(_onTextChanged);
    }
    _internalController?.dispose();
    _flushDebounce();
    super.dispose();
  }

  Color _textColor(BuildContext context) => _effectiveEnabled
      ? AppColors.onSurface(context)
      : AppColors.onSurface(context).withValues(alpha: 0.75);

  Color _iconColor(BuildContext context) => _effectiveEnabled
      ? AppColors.onSurfaceVariant(context)
      : AppColors.onSurfaceVariant(context).withValues(alpha: 0.7);

  Widget _buildSuffixWidget(BuildContext context) {
    if (widget.isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: SizedBox(
          width: widget.iconSize,
          height: widget.iconSize,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              AppColors.primary(context),
            ),
          ),
        ),
      );
    }

    if (!_effectiveEnabled) {
      final iconWidget =
          widget.suffixIcon ?? const Icon(Icons.lock_outline_rounded);
      final suffixTheme = IconThemeData(
        color: widget.suffixIconColor ?? _iconColor(context),
        size: widget.iconSize,
      );

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: IconTheme(data: suffixTheme, child: iconWidget),
      );
    }

    final showClear =
        widget.hasClearIcon &&
        _effectiveController.text.isNotEmpty &&
        _effectiveEnabled;
    final showSuffix = widget.suffixIcon != null;

    if (!showClear && !showSuffix) {
      return const SizedBox.shrink();
    }

    final suffixTheme = IconThemeData(
      color: widget.suffixIconColor ?? _iconColor(context),
      size: widget.iconSize,
    );

    if (showClear && showSuffix) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              _effectiveController.clear();
              widget.onChanged?.call('');
            },
            child: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.md,
                right: AppSpacing.xs,
              ),
              child: Icon(
                Icons.clear,
                size: widget.iconSize,
                color: _iconColor(context),
              ),
            ),
          ),
          GestureDetector(
            onTap: _effectiveEnabled ? widget.onSuffixIconPressed : null,
            child: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.xs,
                right: AppSpacing.md,
              ),
              child: IconTheme(data: suffixTheme, child: widget.suffixIcon!),
            ),
          ),
        ],
      );
    }

    if (showClear) {
      return GestureDetector(
        onTap: () {
          _effectiveController.clear();
          widget.onChanged?.call('');
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Icon(
            Icons.clear,
            size: widget.iconSize,
            color: _iconColor(context),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: _effectiveEnabled ? widget.onSuffixIconPressed : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: IconTheme(data: suffixTheme, child: widget.suffixIcon!),
      ),
    );
  }

  Widget? _buildPrefixWidget() {
    if (widget.prefixIcon == null) return null;
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.xs),
      child: IconTheme(
        data: IconThemeData(color: _iconColor(context), size: widget.iconSize),
        child: widget.prefixIcon!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final suffixWidget = _buildSuffixWidget(context);
    final prefixWidget = _buildPrefixWidget();

    return AppInputField(
      label: widget.label,
      isRequired: widget.isRequired,
      enabled: _effectiveEnabled,
      hasBottomMargin: widget.hasBottomMargin,
      child: TextFormField(
        controller: _effectiveController,
        focusNode: widget.focusNode,
        enabled: _effectiveEnabled,
        readOnly: widget.readOnly || widget.isLoading,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        maxLength: widget.maxLength,
        autofocus: widget.autofocus,
        textCapitalization: widget.textCapitalization,
        validator: widget.validator,
        onSaved: widget.onSaved,
        inputFormatters: widget.inputFormatters,
        autovalidateMode: widget.autoValidateMode,
        onChanged: _handleChanged,
        buildCounter: widget.showCounter
            ? null
            : (
                context, {
                required currentLength,
                required isFocused,
                required maxLength,
              }) => null,
        onFieldSubmitted: (value) {
          _flushDebounce();
          if (widget.textInputAction == TextInputAction.next) {
            if (widget.nextFocusNode != null) {
              FocusScope.of(context).requestFocus(widget.nextFocusNode);
            } else {
              FocusScope.of(context).nextFocus();
            }
          }
          widget.onSubmitted?.call(value);
        },
        style: TextStyle(
          fontSize: 14,
          color: _textColor(context),
          fontWeight: FontWeight.w500,
          height: 1.2,
        ),
        decoration: InputDecoration(
          hintText: widget.hintText ?? "Enter ${widget.label ?? ''}",
          helperText: widget.helperText,
          errorText: widget.errorText,
          helper: widget.helper,
          enabled: _effectiveEnabled,
          prefixIcon: prefixWidget,
          suffixIcon: suffixWidget is SizedBox ? null : suffixWidget,
          contentPadding: widget.contentPadding,
          // Override global filled:true theme when isFilled is false
          filled: widget.isFilled,
          fillColor: widget.isFilled ? null : Colors.transparent,
        ),
      ),
    );
  }
}
