import 'package:flutter/services.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

/// Centralized utility factory for input formatters across the application.
class AppMasks {
  /// Person Name formatter: allows letters, spaces, dots, hyphens, and apostrophes.
  static TextInputFormatter personName() =>
      FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z\s\.\'\-]"));

  /// Aadhaar number format: "1234 5678 9012"
  static MaskTextInputFormatter aadhaar() => MaskTextInputFormatter(
    mask: '#### #### ####',
    filter: {'#': RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  /// 10-digit Indian phone format: "98765 43210"
  static MaskTextInputFormatter phone() => MaskTextInputFormatter(
    mask: '##### #####',
    filter: {'#': RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  /// 6-digit Pincode format: "110070"
  static MaskTextInputFormatter pincode() => MaskTextInputFormatter(
    mask: '######',
    filter: {'#': RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  /// 4-digit Year format: "2024"
  static MaskTextInputFormatter year() => MaskTextInputFormatter(
    mask: '####',
    filter: {'#': RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  /// 6-digit OTP format: "123456"
  static MaskTextInputFormatter otp() => MaskTextInputFormatter(
    mask: '######',
    filter: {'#': RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  /// 24-hour Time format: "08:00"
  static MaskTextInputFormatter time() => MaskTextInputFormatter(
    mask: '##:##',
    filter: {'#': RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  /// Strips formatting masks, spaces, and non-digit characters from phone input to return a clean digit string.
  static String cleanPhone(String? raw) {
    if (raw == null) return '';
    return raw.replaceAll(RegExp(r'\D'), '');
  }

  /// Strips formatting masks, spaces, and non-digit characters from Aadhaar input to return a clean 12-digit string.
  static String cleanAadhaar(String? raw) {
    if (raw == null) return '';
    return raw.replaceAll(RegExp(r'\D'), '');
  }
}
