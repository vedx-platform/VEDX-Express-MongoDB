import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/shared/form/form_fields_config.dart';
import 'package:vedx_frontend/shared/form/form_section.dart';

/// Centralized state management for forms.
/// Handles initialization, nested value resolution, validation, serialization, and focus traversal.
class AppFormController extends GetxController {
  final List<FormSection> sections;
  final Map<String, dynamic>? initialValues;
  final void Function(
    Map<String, dynamic> values,
    void Function(String key, dynamic value) setValue,
  )?
  onValuesChanged;

  final RxMap<String, dynamic> values = <String, dynamic>{}.obs;
  final Map<String, Rxn<dynamic>> _fieldStates = {};

  // Focus Management
  final Map<String, FocusNode> _focusNodes = {};
  final List<String> _orderedFieldNames = [];

  AppFormController({
    required this.sections,
    this.initialValues,
    this.onValuesChanged,
  });

  @override
  void onInit() {
    super.onInit();
    _initializeFocusNodes();
    if (initialValues != null) {
      _loadInitialValues();
    }
  }

  @override
  void onClose() {
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    _focusNodes.clear();
    super.onClose();
  }

  void _initializeFocusNodes() {
    for (final section in sections) {
      for (final element in section.fields) {
        if (element is FormFieldConfig) {
          final fullName = element.getFullName(section.prefix);
          _orderedFieldNames.add(fullName);
          _focusNodes[fullName] = FocusNode(debugLabel: fullName);
        }
      }
    }
  }

  FocusNode getFocusNode(String key) {
    if (!_focusNodes.containsKey(key)) {
      _focusNodes[key] = FocusNode(debugLabel: key);
      if (!_orderedFieldNames.contains(key)) {
        _orderedFieldNames.add(key);
      }
    }
    return _focusNodes[key]!;
  }

  FocusNode? getNextFocusNode(String key) {
    final currentIndex = _orderedFieldNames.indexOf(key);
    if (currentIndex != -1 && currentIndex < _orderedFieldNames.length - 1) {
      final nextKey = _orderedFieldNames[currentIndex + 1];
      return getFocusNode(nextKey);
    }
    return null;
  }

  TextInputAction getTextInputAction(String key) {
    final currentIndex = _orderedFieldNames.indexOf(key);
    if (currentIndex != -1 && currentIndex < _orderedFieldNames.length - 1) {
      return TextInputAction.next;
    }
    return TextInputAction.done;
  }

  void _loadInitialValues() {
    for (final section in sections) {
      for (final element in section.fields) {
        if (element is FormFieldConfig) {
          final fullName = element.getFullName(section.prefix);
          final rawVal = _resolveNestedValue(initialValues!, fullName);
          if (rawVal != null) {
            values[fullName] = rawVal;
            getFieldRx(fullName).value = rawVal;
          }
        }
      }
    }
  }

  /// Resolves a nested value from a map using dot notation (e.g., 'address.city')
  dynamic _resolveNestedValue(Map<String, dynamic> map, String key) {
    if (map.containsKey(key)) return map[key];
    final parts = key.split('.');
    if (parts.length == 1) return null;
    dynamic current = map;
    for (final part in parts) {
      if (current is! Map || !current.containsKey(part)) return null;
      current = current[part];
    }
    return current;
  }

  Rxn<dynamic> getFieldRx(String key) {
    if (!_fieldStates.containsKey(key)) {
      _fieldStates[key] = Rxn<dynamic>();
    }
    return _fieldStates[key]!;
  }

  /// Programmatically sets a field value, triggering reactivity.
  void setFieldValue(String key, dynamic value) {
    if (values[key] != value) {
      values[key] = value;
      getFieldRx(key).value = value;

      if (onValuesChanged != null) {
        onValuesChanged!(values, setFieldValue);
      }
    }
  }

  /// Gets a field value granularly (avoids subscribing to the entire RxMap).
  dynamic getFieldValue(String key) => getFieldRx(key).value;

  /// Builds the submission data map from current form values (flat map).
  Map<String, dynamic> buildSubmissionData() {
    return Map<String, dynamic>.from(values);
  }

  /// Returns true if the current form values differ from initial values
  bool hasChanges(Map<String, dynamic> submissionData) {
    if (initialValues == null || initialValues!.isEmpty) {
      // In create mode, check if any value is set
      for (final val in submissionData.values) {
        if (val != null && val != false && val != "") {
          if (val is List && val.isEmpty) continue;
          if (val is Map && val.isEmpty) continue;
          return true;
        }
      }
      return false;
    }

    for (final section in sections) {
      for (final element in section.fields) {
        if (element is FormFieldConfig) {
          final fullName = element.getFullName(section.prefix);
          final currentVal = submissionData[fullName];
          final initialRaw = _resolveNestedValue(initialValues!, fullName);

          if (!_areValuesEqual(currentVal, initialRaw)) {
            return true;
          }
        }
      }
    }
    return false;
  }

  /// Compares two values deeply (handles Lists and Maps)
  bool _areValuesEqual(dynamic val1, dynamic val2) {
    if (val1 == val2) return true;
    if (val1 == null || val2 == null) return false;

    if (val1 is List && val2 is List) {
      if (val1.length != val2.length) return false;
      for (int i = 0; i < val1.length; i++) {
        if (!_areValuesEqual(val1[i], val2[i])) return false;
      }
      return true;
    }

    if (val1 is Map && val2 is Map) {
      if (val1.length != val2.length) return false;
      for (final key in val1.keys) {
        if (!val2.containsKey(key)) return false;
        if (!_areValuesEqual(val1[key], val2[key])) return false;
      }
      return true;
    }

    return false;
  }
}
