import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/shared/components/filter_chip.dart';
import 'package:vedx_frontend/shared/components/input_field.dart';
import 'package:vedx_frontend/shared/utils/date_utils.dart';

class AppTimePicker extends StatefulWidget {
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?>? onChanged;
  final FormFieldSetter<TimeOfDay>? onSaved;
  final FormFieldValidator<TimeOfDay>? validator;
  final AutovalidateMode autovalidateMode;
  final TimeOfDay? initialTime;
  final String? label;
  final String? hintText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final TextAlign textAlign;
  final bool isRequired;
  final bool enabled;
  final bool isFilterChip;
  final bool hasBottomMargin;
  final FocusNode? focusNode;

  /// When [false], removes the background fill from the input, overriding
  /// the global theme. The border and all other styles are preserved.
  final bool isFilled;

  const AppTimePicker({
    super.key,
    this.value,
    this.onChanged,
    this.onSaved,
    this.validator,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.initialTime,
    this.label,
    this.hintText,
    this.suffixIcon,
    this.prefixIcon,
    this.textAlign = TextAlign.start,
    this.isRequired = false,
    this.enabled = true,
    this.isFilterChip = false,
    this.hasBottomMargin = true,
    this.focusNode,
    this.isFilled = false,
  });

  @override
  State<AppTimePicker> createState() => _AppTimePickerState();
}

class _AppTimePickerState extends State<AppTimePicker> {
  final GlobalKey<FormFieldState<TimeOfDay>> _formFieldKey = GlobalKey<FormFieldState<TimeOfDay>>();

  @override
  void didUpdateWidget(covariant AppTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _formFieldKey.currentState?.didChange(widget.value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<TimeOfDay>(
      key: _formFieldKey,
      initialValue: widget.value,
      onSaved: widget.onSaved,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      builder: (FormFieldState<TimeOfDay> state) {
        final currentValue = state.value;
        final errorText = state.errorText;

        return _AppTimePickerWidget(
          value: currentValue,
          onChanged: widget.enabled
              ? (v) {
                  state.didChange(v);
                  widget.onChanged?.call(v);
                }
              : null,
          initialTime: widget.initialTime,
          label: widget.label,
          hintText: widget.hintText,
          suffixIcon: widget.suffixIcon,
          prefixIcon: widget.prefixIcon,
          textAlign: widget.textAlign,
          isRequired: widget.isRequired,
          errorText: errorText,
          enabled: widget.enabled,
          isFilterChip: widget.isFilterChip,
          hasBottomMargin: widget.hasBottomMargin,
          focusNode: widget.focusNode,
          isFilled: widget.isFilled,
        );
      },
    );
  }
}

class _AppTimePickerWidget extends StatefulWidget {
  const _AppTimePickerWidget({
    required this.value,
    this.onChanged,
    this.initialTime,
    this.label,
    this.hintText,
    this.suffixIcon,
    this.prefixIcon,
    this.textAlign = TextAlign.start,
    this.isRequired = false,
    this.errorText,
    this.enabled = true,
    this.isFilterChip = false,
    this.hasBottomMargin = true,
    this.focusNode,
    this.isFilled = false,
  });

  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?>? onChanged;
  final TimeOfDay? initialTime;
  final String? label;
  final String? hintText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final TextAlign textAlign;
  final bool isRequired;
  final String? errorText;
  final bool enabled;
  final bool isFilterChip;
  final bool hasBottomMargin;
  final FocusNode? focusNode;

  /// When [false], removes the background fill from the input, overriding
  /// the global theme. The border and all other styles are preserved.
  final bool isFilled;

  @override
  State<_AppTimePickerWidget> createState() => _AppTimePickerWidgetState();
}

class _AppTimePickerWidgetState extends State<_AppTimePickerWidget> {
  late FocusNode _effectiveFocusNode;
  bool _ownsFocusNode = false;

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode = widget.focusNode ?? FocusNode();
    _ownsFocusNode = widget.focusNode == null;
    _effectiveFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    setState(() {});
  }

  @override
  void didUpdateWidget(covariant _AppTimePickerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      _effectiveFocusNode.removeListener(_onFocusChanged);
      if (_ownsFocusNode) _effectiveFocusNode.dispose();
      _effectiveFocusNode = widget.focusNode ?? FocusNode();
      _ownsFocusNode = widget.focusNode == null;
      _effectiveFocusNode.addListener(_onFocusChanged);
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_onFocusChanged);
    if (_ownsFocusNode) _effectiveFocusNode.dispose();
    super.dispose();
  }

  Widget? _buildPrefixWidget(BuildContext context) {
    if (widget.prefixIcon == null) return null;
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.xs),
      child: IconTheme(
        data: IconThemeData(
          color: widget.enabled
              ? AppColors.onSurfaceVariant(context)
              : AppColors.onSurfaceVariant(context).withValues(alpha: 0.7),
          size: 20.0,
        ),
        child: widget.prefixIcon!,
      ),
    );
  }

  Widget _buildSuffixWidget(BuildContext context) {
    final iconWidget =
        widget.suffixIcon ??
        (!widget.enabled
            ? const Icon(Icons.lock_outline_rounded)
            : const Icon(Icons.access_time));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: IconTheme(
        data: IconThemeData(
          color: widget.enabled
              ? AppColors.onSurfaceVariant(context)
              : AppColors.onSurfaceVariant(context).withValues(alpha: 0.7),
          size: 20.0,
        ),
        child: iconWidget,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormField<TimeOfDay?>(
      initialValue: widget.value,
      validator: (_) => widget.isRequired
          ? validateRequiredField(widget.value, widget.label ?? 'Time')
          : null,
      builder: (state) {
        final bool hasValue = widget.value != null;
        final String? displayText = hasValue
            ? AppDateUtils.formatTimeOfDay(widget.value!)
            : null;

        if (widget.isFilterChip) {
          return Focus(
            focusNode: _effectiveFocusNode,
            canRequestFocus: widget.enabled,
            onKeyEvent: (node, event) {
              if (widget.enabled &&
                  event is KeyDownEvent &&
                  (event.logicalKey == LogicalKeyboardKey.enter ||
                      event.logicalKey == LogicalKeyboardKey.space)) {
                _selectTime(context, state);
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: AppFilterChip(
              label: displayText ?? widget.hintText ?? 'Select Time',
              hasValue: hasValue,
              enabled: widget.enabled,
              errorText: state.errorText,
              onTap: () async => _selectTime(context, state),
            ),
          );
        }

        return AppInputField(
          label: widget.label,
          isRequired: widget.isRequired,
          enabled: widget.enabled,
          hasBottomMargin: widget.hasBottomMargin,
          child: Focus(
            focusNode: _effectiveFocusNode,
            canRequestFocus: widget.enabled,
            onKeyEvent: (node, event) {
              if (widget.enabled &&
                  event is KeyDownEvent &&
                  (event.logicalKey == LogicalKeyboardKey.enter ||
                      event.logicalKey == LogicalKeyboardKey.space)) {
                _selectTime(context, state);
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: GestureDetector(
              onTap: widget.enabled
                  ? () async => _selectTime(context, state)
                  : null,
              child: AnimatedBuilder(
                animation: _effectiveFocusNode,
                builder: (context, child) => InputDecorator(
                  isFocused: _effectiveFocusNode.hasFocus,
                  isEmpty: !hasValue,
                  decoration: InputDecoration(
                    hintText: widget.hintText ?? 'Select Time',
                    errorText: state.errorText,
                    enabled: widget.enabled,
                    prefixIcon: _buildPrefixWidget(context),
                    suffixIcon: _buildSuffixWidget(context),
                    // Override global filled:true theme when isFilled is false
                    filled: widget.isFilled,
                    fillColor: widget.isFilled ? null : Colors.transparent,
                  ),
                  child: Text(
                    displayText ?? ' ',
                    textAlign: widget.textAlign,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: widget.enabled
                          ? AppColors.onSurface(context)
                          : AppColors.onSurface(
                              context,
                            ).withValues(alpha: 0.75),
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _selectTime(
    BuildContext context,
    FormFieldState<TimeOfDay?> state,
  ) async {
    if (!widget.enabled) return;

    final TimeOfDay safeInitialTime =
        widget.value ?? widget.initialTime ?? TimeOfDay.now();

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: safeInitialTime,
    );

    if (picked != null && picked != widget.value) {
      state.didChange(picked);
      widget.onChanged?.call(picked);
    }
  }
}
