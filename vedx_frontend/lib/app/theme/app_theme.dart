import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/component_themes/app_bar_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/app_color_scheme.dart';
import 'package:vedx_frontend/app/theme/component_themes/app_text_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/bottom_sheet_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/card_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/checkbox_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/chip_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/dialog_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/divider_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/elevated_button_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/filled_button_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/floating_action_button_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/icon_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/input_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/list_tile_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/menu_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/navigation_bar_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/navigation_rail_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/outlined_button_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/popup_menu_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/progress_indicator_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/radio_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/segmented_button_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/slider_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/snack_bar_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/switch_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/tab_bar_theme.dart';
import 'package:vedx_frontend/app/theme/component_themes/text_button_theme.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

class AppTheme {
  /// Light Theme
  static ThemeData light({Color? primaryColor}) {
    return _build(brightness: Brightness.light, primaryColor: primaryColor);
  }

  /// Dark Theme
  static ThemeData dark({Color? primaryColor}) {
    return _build(brightness: Brightness.dark, primaryColor: primaryColor);
  }

  /// Shared Theme Builder
  static ThemeData _build({
    required Brightness brightness,
    Color? primaryColor,
  }) {
    final isDark = brightness == Brightness.dark;
    final primary = primaryColor ?? AppColors.primary500;

    final colorScheme = isDark
        ? AppColorScheme.dark(primaryColor: primary)
        : AppColorScheme.light(primaryColor: primary);
    final textTheme = isDark ? AppTextTheme.dark : AppTextTheme.light;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Inter',
      colorScheme: colorScheme,
      textTheme: textTheme,

      // Widget Themes Composition
      inputDecorationTheme: AppInputTheme.build(colorScheme, textTheme),
      filledButtonTheme: AppFilledButtonTheme.build(colorScheme, textTheme),
      elevatedButtonTheme: AppElevatedButtonTheme.build(colorScheme, textTheme),
      outlinedButtonTheme: AppOutlinedButtonTheme.build(colorScheme, textTheme),
      textButtonTheme: AppTextButtonTheme.build(colorScheme, textTheme),
      floatingActionButtonTheme: AppFloatingActionButtonTheme.build(
        colorScheme,
        textTheme,
      ),
      chipTheme: AppChipTheme.build(colorScheme, textTheme),
      cardTheme: AppCardTheme.build(colorScheme, textTheme),
      appBarTheme: AppAppBarTheme.build(colorScheme, textTheme),
      dialogTheme: AppDialogTheme.build(colorScheme, textTheme),
      dividerTheme: AppDividerTheme.build(colorScheme, textTheme),
      listTileTheme: AppListTileTheme.build(colorScheme, textTheme),
      bottomSheetTheme: AppBottomSheetTheme.build(colorScheme, textTheme),
      navigationBarTheme: AppNavigationBarTheme.build(colorScheme, textTheme),
      navigationRailTheme: AppNavigationRailTheme.build(colorScheme, textTheme),
      tabBarTheme: AppTabBarTheme.build(colorScheme, textTheme),
      checkboxTheme: AppCheckboxTheme.build(colorScheme, textTheme),
      radioTheme: AppRadioTheme.build(colorScheme, textTheme),
      switchTheme: AppSwitchTheme.build(colorScheme, textTheme),
      sliderTheme: AppSliderTheme.build(colorScheme, textTheme),
      progressIndicatorTheme: AppProgressIndicatorTheme.build(
        colorScheme,
        textTheme,
      ),
      snackBarTheme: AppSnackBarTheme.build(colorScheme, textTheme),
      popupMenuTheme: AppDialogMenuTheme.build(colorScheme, textTheme),
      menuTheme: AppMenuTheme.build(colorScheme, textTheme),
      segmentedButtonTheme: AppSegmentedButtonTheme.build(
        colorScheme,
        textTheme,
      ),
      iconTheme: AppIconTheme.build(colorScheme, textTheme),
    );
  }
}
