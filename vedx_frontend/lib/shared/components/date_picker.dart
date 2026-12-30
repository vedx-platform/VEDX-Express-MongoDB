import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/shared/components/filter_chip.dart';
import 'package:vedx_frontend/shared/components/input_field.dart';
import 'package:vedx_frontend/shared/utils/date_utils.dart';

class AppDatePicker extends StatefulWidget {
  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime?>? onChanged;
  final FormFieldSetter<DateTime>? onSaved;
  final FormFieldValidator<DateTime>? validator;
  final AutovalidateMode autoValidateMode;
  final DateTime? initialDate;
  final String? label;
  final String? hintText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final TextAlign textAlign;
  final bool isFilterChip;
  final bool isRequired;
  final bool enabled;
  final bool hasBottomMargin;
  final FocusNode? focusNode;

  /// When [false], removes the background fill from the input, overriding
  /// the global theme. The border and all other styles are preserved.
  final bool isFilled;

  const AppDatePicker({
    super.key,
    this.value,
    required this.firstDate,
    required this.lastDate,
    this.onChanged,
    this.onSaved,
    this.validator,
    this.autoValidateMode = AutovalidateMode.onUserInteraction,
    this.initialDate,
    this.label,
    this.hintText,
    this.suffixIcon,
    this.prefixIcon,
    this.textAlign = TextAlign.start,
    this.isFilterChip = false,
    this.isRequired = false,
    this.enabled = true,
    this.hasBottomMargin = true,
    this.focusNode,
    this.isFilled = false,
  });

  @override
  State<AppDatePicker> createState() => _AppDatePickerState();
}

class _AppDatePickerState extends State<AppDatePicker> {
  final GlobalKey<FormFieldState<DateTime>> _formFieldKey =
      GlobalKey<FormFieldState<DateTime>>();

  @override
  void didUpdateWidget(covariant AppDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _formFieldKey.currentState?.didChange(widget.value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      key: _formFieldKey,
      initialValue: widget.value,
      onSaved: widget.onSaved,
      validator: widget.validator,
      autovalidateMode: widget.autoValidateMode,
      builder: (FormFieldState<DateTime> state) {
        final currentValue = state.value;
        final errorText = state.errorText;

        return _AppDatePickerWidget(
          value: currentValue,
          onChanged: widget.enabled
              ? (v) {
                  state.didChange(v);
                  widget.onChanged?.call(v);
                }
              : null,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          initialDate: widget.initialDate,
          label: widget.label,
          hintText: widget.hintText,
          suffixIcon: widget.suffixIcon,
          prefixIcon: widget.prefixIcon,
          textAlign: widget.textAlign,
          isFilterChip: widget.isFilterChip,
          isRequired: widget.isRequired,
          errorText: errorText,
          enabled: widget.enabled,
          hasBottomMargin: widget.hasBottomMargin,
          focusNode: widget.focusNode,
          isFilled: widget.isFilled,
        );
      },
    );
  }
}

class _AppDatePickerWidget extends StatefulWidget {
  const _AppDatePickerWidget({
    required this.value,
    this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.initialDate,
    this.label,
    this.hintText,
    this.suffixIcon,
    this.prefixIcon,
    this.textAlign = TextAlign.start,
    this.isFilterChip = false,
    this.isRequired = false,
    this.errorText,
    this.enabled = true,
    this.hasBottomMargin = true,
    this.focusNode,
    this.isFilled = false,
  });

  final DateTime? value;
  final ValueChanged<DateTime?>? onChanged;
  final DateTime? initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final String? label;
  final String? hintText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final TextAlign textAlign;
  final bool isFilterChip;
  final bool isRequired;
  final String? errorText;
  final bool enabled;
  final bool hasBottomMargin;
  final FocusNode? focusNode;

  /// When [false], removes the background fill from the input, overriding
  /// the global theme. The border and all other styles are preserved.
  final bool isFilled;

  @override
  State<_AppDatePickerWidget> createState() => _AppDatePickerWidgetState();
}

class _AppDatePickerWidgetState extends State<_AppDatePickerWidget> {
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
  void didUpdateWidget(covariant _AppDatePickerWidget oldWidget) {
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
            : const Icon(Icons.calendar_month));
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
    return FormField<DateTime?>(
      initialValue: widget.value,
      validator: (_) => widget.isRequired
          ? validateRequiredField(widget.value, widget.label ?? 'Date')
          : null,
      builder: (state) {
        final bool hasValue = widget.value != null;
        final String? displayText = hasValue
            ? AppDateUtils.formatDate(widget.value!)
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
                _selectDate(context, state);
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: AppFilterChip(
              label: displayText ?? widget.hintText ?? 'Select Date',
              hasValue: hasValue,
              enabled: widget.enabled,
              errorText: state.errorText,
              onTap: () async => _selectDate(context, state),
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
                _selectDate(context, state);
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: GestureDetector(
              onTap: widget.enabled
                  ? () async => _selectDate(context, state)
                  : null,
              child: AnimatedBuilder(
                animation: _effectiveFocusNode,
                builder: (context, child) => InputDecorator(
                  isFocused: _effectiveFocusNode.hasFocus,
                  isEmpty: !hasValue,
                  decoration: InputDecoration(
                    hintText: widget.hintText ?? 'Select Date',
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

  Future<void> _selectDate(
    BuildContext context,
    FormFieldState<DateTime?> state,
  ) async {
    if (!widget.enabled) return;

    final DateTime base = widget.value ?? widget.initialDate ?? widget.lastDate;
    final DateTime safeInitialDate = _clampDate(base);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: safeInitialDate,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
    );

    if (picked != null && picked != widget.value) {
      state.didChange(picked);
      widget.onChanged?.call(picked);
    }
  }

  DateTime _clampDate(DateTime date) {
    if (date.isBefore(widget.firstDate)) return widget.firstDate;
    if (date.isAfter(widget.lastDate)) return widget.lastDate;
    return date;
  }
}
