class AppDurations {
  const AppDurations._();

  /// 100ms - Quick feedback (tap, hover)
  static const Duration veryFast = Duration(milliseconds: 100);

  /// 200ms - Small UI transitions
  static const Duration fast = Duration(milliseconds: 200);

  /// 300ms - Default animations
  static const Duration medium = Duration(milliseconds: 300);

  /// 500ms - Larger component transitions
  static const Duration slow = Duration(milliseconds: 500);

  /// 700ms - Screen/page or emphasized animations
  static const Duration verySlow = Duration(milliseconds: 700);
}
