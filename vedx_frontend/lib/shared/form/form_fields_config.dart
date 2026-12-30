import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_extension.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_purpose.dart';
import 'package:vedx_frontend/shared/utils/date_utils.dart';

import 'package:vedx_frontend/shared/components/date_picker.dart';
import 'package:vedx_frontend/shared/components/dropdown.dart';
import 'package:vedx_frontend/shared/components/file_picker.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/text_field.dart';
import 'package:vedx_frontend/shared/components/time_picker.dart';
import 'package:vedx_frontend/shared/components/toggle.dart';
import 'package:vedx_frontend/shared/form/app_form_controller.dart';

abstract class FormElement {
  const FormElement();
  Widget build(AppFormController controller, {String? sectionPrefix});
}

abstract class FormFieldConfig extends FormElement {
  final String name;
  final String label;
  final bool isRequired;
  final bool enabled;

  /// Optional validator that returns an error message if validation fails,
  /// or null if the value is valid.
  final String? Function(dynamic value)? validator;

  const FormFieldConfig({
    required this.name,
    required this.label,
    this.isRequired = false,
    this.enabled = true,
    this.validator,
  });



  /// Validates the value based on generic required constraint and custom validator
  String? validate(dynamic value) {
    if (isRequired) {
      if (value == null ||
          (value is String && value.trim().isEmpty) ||
          (value is List && value.isEmpty)) {
        return "This field is required";
      }
    }
    if (validator != null) {
      return validator!(value);
    }
    return null;
  }

  String getFullName(String? prefix) => prefix != null ? '$prefix.$name' : name;
}

/* =========================================================
   SECTION HEADER
========================================================= */
class AppSectionHeaderConfig extends FormElement {
  final String title;

  const AppSectionHeaderConfig({required this.title});

  @override
  Widget build(AppFormController controller, {String? sectionPrefix}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: AppText.titleLarge(title),
    );
  }
}

/* =========================================================
   TEXT FIELD
========================================================= */
class AppTextFieldConfig extends FormFieldConfig {
  final TextInputType keyboardType;
  final int? maxLines;
  final int? maxLength;
  final bool obscureText;
  final String? hintText;
  final List<TextInputFormatter>? inputFormatters;

  const AppTextFieldConfig({
    required super.name,
    required super.label,
    super.isRequired,
    super.enabled,
    super.validator,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.maxLength,
    this.obscureText = false,
    this.hintText,
    this.inputFormatters,
  });

  @override
  Widget build(AppFormController controller, {String? sectionPrefix}) {
    final fullName = getFullName(sectionPrefix);
    return Obx(() {
      final value = controller.getFieldValue(fullName);

      return AppTextField(
        focusNode: controller.getFocusNode(fullName),
        nextFocusNode: controller.getNextFocusNode(fullName),
        textInputAction: controller.getTextInputAction(fullName),
        label: label,
        initialValue: value?.toString(),
        keyboardType: keyboardType,
        maxLines: maxLines,
        maxLength: maxLength,
        isRequired: isRequired,
        enabled: enabled,
        onChanged: (v) => controller.setFieldValue(fullName, v),
        onSaved: (v) => controller.setFieldValue(fullName, v),
        validator: validate,
        obscureText: obscureText,
        hintText: hintText,
        inputFormatters: inputFormatters,
      );
    });
  }
}

/* =========================================================
   SELECTION FIELD
========================================================= */
class AppDropdownFieldConfig<T> extends FormFieldConfig {
  final PaginatedFetcher<T>? fetcher;
  final String Function(T) labelBuilder;
  final String? Function(T)? descriptionBuilder;
  final dynamic Function(T)? leadingBuilder;
  final Widget? Function(T)? trailingBuilder;
  final Color? Function(T)? colorBuilder;
  final bool isMultiSelect;
  final bool isFilterChip;
  final Map<String, dynamic>? filters;
  final List<T>? items;
  final List<T> Function(Map<String, dynamic> values)? itemsBuilder;
  final Future<List<T>> Function(String query)? onSearch;
  final Widget Function(
    BuildContext context,
    T item,
    bool isSelected,
    VoidCallback onTap,
  )?
  itemBuilder;

  const AppDropdownFieldConfig({
    required super.name,
    required super.label,
    required this.labelBuilder,
    this.descriptionBuilder,
    this.leadingBuilder,
    this.trailingBuilder,
    this.colorBuilder,
    this.fetcher,
    this.isMultiSelect = false,
    this.filters,
    this.isFilterChip = false,
    this.items,
    this.itemsBuilder,
    this.onSearch,
    this.itemBuilder,
    super.isRequired,
    super.enabled,
    super.validator,
  }) : assert(
         fetcher != null ||
             items != null ||
             itemsBuilder != null ||
             onSearch != null,
         'Either fetcher, items, itemsBuilder or onSearch must be provided',
       );

  @override
  Widget build(AppFormController controller, {String? sectionPrefix}) {
    final fullName = getFullName(sectionPrefix);
    return Obx(() {
      final value = controller.getFieldValue(fullName);
      final effectiveItems =
          itemsBuilder?.call(controller.values) ?? items ?? const [];

      return AppDropdown<T>(
        focusNode: controller.getFocusNode(fullName),
        key: ValueKey("selection_${fullName}_${effectiveItems.length}"),
        label: label,
        items: effectiveItems,
        isRequired: isRequired,
        isMultiSelect: isMultiSelect,
        labelBuilder: labelBuilder,
        descriptionBuilder: descriptionBuilder,
        leadingBuilder: leadingBuilder,
        trailingBuilder: trailingBuilder,
        colorBuilder: colorBuilder,
        paginatedFetcher: fetcher,
        filters: filters,
        isFilterChip: isFilterChip,
        onSearch: onSearch,
        itemBuilder: itemBuilder,
        enabled: enabled,
        initialValue: isMultiSelect
            ? (value is List ? value.cast<T>() : <T>[])
            : (value is T ? value : null),
        onChanged: (v) {
          if (isMultiSelect) {
            controller.setFieldValue(fullName, (v as List?)?.cast<T>() ?? <T>[]);
          } else {
            controller.setFieldValue(fullName, v is T ? v : null);
          }
        },
        onSaved: (v) {
          if (isMultiSelect) {
            controller.setFieldValue(fullName, (v as List?)?.cast<T>() ?? <T>[]);
          } else {
            controller.setFieldValue(fullName, v is T ? v : null);
          }
        },
        validator: validate,
      );
    });
  }
}

/* =========================================================
   DATE FIELD
========================================================= */
class AppDateFieldConfig extends FormFieldConfig {
  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime? initialDate;
  final String? hintText;
  final bool isFilterChip;

  const AppDateFieldConfig({
    required super.name,
    required super.label,
    required this.firstDate,
    required this.lastDate,
    this.initialDate,
    this.hintText,
    this.isFilterChip = false,
    super.isRequired,
    super.validator,
    super.enabled,
  });

  @override
  Widget build(AppFormController controller, {String? sectionPrefix}) {
    final fullName = getFullName(sectionPrefix);
    return Obx(() {
      final value = controller.getFieldValue(fullName);
      final DateTime? date = value is DateTime ? value : null;

      return AppDatePicker(
        focusNode: controller.getFocusNode(fullName),
        label: label,
        hintText: hintText ?? "Select $label",
        value: date,
        firstDate: firstDate,
        lastDate: lastDate,
        initialDate: initialDate,
        isRequired: isRequired,
        isFilterChip: isFilterChip,
        onChanged: (d) => controller.setFieldValue(fullName, d),
        onSaved: (d) => controller.setFieldValue(fullName, d),
        validator: validate,
        enabled: enabled,
      );
    });
  }
}

/* =========================================================
   TIME FIELD
========================================================= */
class AppTimeFieldConfig extends FormFieldConfig {
  const AppTimeFieldConfig({
    required super.name,
    required super.label,
    super.isRequired,
    super.validator,
    super.enabled,
  });

  @override
  Widget build(AppFormController controller, {String? sectionPrefix}) {
    final fullName = getFullName(sectionPrefix);
    return Obx(() {
      final value = controller.getFieldValue(fullName);
      
      TimeOfDay? time;
      if (value is TimeOfDay) {
        time = value;
      } else if (value is String) {
        time = AppDateUtils.parse24hTime(value);
      }

      return AppTimePicker(
        focusNode: controller.getFocusNode(fullName),
        label: label,
        value: time,
        isRequired: isRequired,
        onChanged: (t) => controller.setFieldValue(fullName, t),
        onSaved: (t) => controller.setFieldValue(fullName, t),
        validator: validate,
        enabled: enabled,
      );
    });
  }
}

/* =========================================================
   FILE FIELD
========================================================= */
class AppFilePickerFieldConfig extends FormFieldConfig {
  final FilePurpose purpose;
  final bool? isMulti;
  final int? maxSizeMB;
  final List<FileExtension>? allowedExtensions;

  const AppFilePickerFieldConfig({
    required super.name,
    required super.label,
    required this.purpose,
    this.isMulti,
    this.maxSizeMB,
    this.allowedExtensions,
    super.isRequired,
    super.validator,
    super.enabled,
  });

  @override
  Widget build(AppFormController controller, {String? sectionPrefix}) {
    final fullName = getFullName(sectionPrefix);
    return Obx(() {
      final value = controller.getFieldValue(fullName);

      return AppFilePicker(
        focusNode: controller.getFocusNode(fullName),
        label: label,
        purpose: purpose,
        allowMultiple: isMulti,
        maxSizeMB: maxSizeMB,
        allowedExtensions: allowedExtensions,
        isRequired: isRequired,
        value: value,
        onChanged: (v) => controller.setFieldValue(fullName, v),
        onSaved: (v) => controller.setFieldValue(fullName, v),
        validator: validate,
        enabled: enabled,
      );
    });
  }
}

/* =========================================================
   SWITCH FIELD
========================================================= */
class AppSwitchFieldConfig extends FormFieldConfig {
  const AppSwitchFieldConfig({
    required super.name,
    required super.label,
    super.isRequired,
    super.enabled,
    super.validator,
  });

  @override
  Widget build(AppFormController controller, {String? sectionPrefix}) {
    final fullName = getFullName(sectionPrefix);
    return Obx(() {
      final value = controller.getFieldValue(fullName);
      final bool boolValue = value is bool ? value : false;

      return AppToggle(
        focusNode: controller.getFocusNode(fullName),
        label: label,
        value: boolValue,
        enabled: enabled,
        onChanged: (v) => controller.setFieldValue(fullName, v),
        onSaved: (v) => controller.setFieldValue(fullName, v),
        validator: validate,
      );
    });
  }
}

/* =========================================================
   CUSTOM FIELD
========================================================= */
class AppCustomFieldConfig extends FormFieldConfig {
  final Widget Function(AppFormController controller) builder;

  const AppCustomFieldConfig({
    required super.name,
    required super.label,
    required this.builder,
    super.isRequired,
    super.validator,
  });

  @override
  Widget build(AppFormController controller, {String? sectionPrefix}) {
    // Custom field should handle its own Obx mapping using controller
    return builder(controller);
  }
}
