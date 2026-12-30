import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';

final class AppBottomSheetTheme {
  AppBottomSheetTheme._();

  static BottomSheetThemeData build(ColorScheme colors, TextTheme textTheme) {
    return const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.lgValue),
        ),
      ),
      elevation: 4,
      clipBehavior: Clip.antiAlias,
      showDragHandle: false,
    );
  }
}
