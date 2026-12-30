// theme_settings_page.dart
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/base_colors.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/gradients.dart';
import 'package:vedx_frontend/features/theme/presentation/controllers/theme_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/checkbox.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/circular_progress.dart';
import 'package:vedx_frontend/shared/components/date_picker.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/dropdown.dart';
import 'package:vedx_frontend/shared/components/progress_bar.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/text_field.dart';
import 'package:vedx_frontend/shared/components/time_picker.dart';
import 'package:vedx_frontend/shared/components/toggle.dart';
import 'package:vedx_frontend/shared/widgets/full_screen_loading.dart';

class ThemeSettingsPage extends StatefulWidget {
  const ThemeSettingsPage({super.key});

  @override
  State<ThemeSettingsPage> createState() => _ThemeSettingsPageState();
}

class _ThemeSettingsPageState extends State<ThemeSettingsPage> {
  bool _checkboxValue = false;
  bool _toggleValue = false;
  String? _dropdownValue;
  String? _dropdownFilterValue;
  final List<String> _multiSelectValues = [];
  final TextEditingController _textController = TextEditingController();
  double _progressValue = 0.7;
  DateTime? _selectedDate;
  DateTime? _selectedFilterDate;
  TimeOfDay? _selectedTime;
  TimeOfDay? _selectedFilterTime;
  final ThemeController themeController = ThemeController.instance;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _progressValue = 0.7);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  /* =========================================================
     BACKDROP — muted, editorial navy
  ========================================================= */

  Widget _buildBackdrop(BuildContext context) {
    final isDark = AppColors.isDarkMode(context);
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: isDark
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF101B2E),
                        Color(0xFF0A1322),
                        Color(0xFF05090F),
                      ],
                      stops: [0.0, 0.55, 1.0],
                    )
                  : const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFEEF2F8),
                        Color(0xFFE5EBF4),
                        Color(0xFFD9E1EC),
                      ],
                      stops: [0.0, 0.55, 1.0],
                    ),
            ),
          ),

          // Muted ambient orbs — low chroma, soft, wide
          if (isDark) ...[
            _orb(
              alignment: const Alignment(-0.85, -0.95),
              size: 420,
              color: const Color(0xFF2C3E5C).withValues(alpha: 0.55),
            ),
            _orb(
              alignment: const Alignment(0.95, -0.65),
              size: 320,
              color: const Color(0xFF3A3B5C).withValues(alpha: 0.35),
            ),
            _orb(
              alignment: const Alignment(-0.55, 0.40),
              size: 360,
              color: const Color(0xFF274A5A).withValues(alpha: 0.32),
            ),
            _orb(
              alignment: const Alignment(0.90, 0.80),
              size: 380,
              color: const Color(0xFF2C3E5C).withValues(alpha: 0.42),
            ),
            _orb(
              alignment: const Alignment(0.10, 1.15),
              size: 440,
              color: const Color(0xFF32325A).withValues(alpha: 0.30),
            ),
          ],
        ],
      ),
    );
  }

  Widget _orb({
    required Alignment alignment,
    required double size,
    required Color color,
  }) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0.0)],
            stops: const [0.0, 1.0],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Theme Settings'),
      body: Stack(
        children: [
          _buildBackdrop(context),
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 28),

                _buildSection(
                  context,
                  title: 'Theme Configuration',
                  subtitle: 'Appearance, color scheme and accent',
                  icon: Icons.tune,
                  children: [
                    _buildThemeModeSection(),
                    const SizedBox(height: 20),
                    _buildColorSchemeSection(),
                  ],
                ),

                _buildSection(
                  context,
                  title: 'Full Screen Loading',
                  subtitle: 'Overlay loading indicator',
                  icon: Icons.refresh,
                  children: [
                    AppButton(
                      label: "Full Screen Loading",
                      onPressed: () {
                        AppFullScreenLoading.show(context: context);
                        Future.delayed(const Duration(seconds: 5), () {
                          AppFullScreenLoading.hide();
                        });
                      },
                    ),
                  ],
                ),

                _buildSection(
                  context,
                  title: 'Input Components',
                  subtitle: 'Buttons, fields, selection controls and pickers',
                  icon: Icons.input,
                  children: [
                    _buildButtonsSection(),
                    const SizedBox(height: 20),
                    _buildTextFieldsSection(),
                    const SizedBox(height: 20),
                    _buildSelectionControlsSection(),
                    const SizedBox(height: 20),
                    _buildDropdownsSection(),
                  ],
                ),

                _buildSection(
                  context,
                  title: 'Data Display',
                  subtitle: 'Avatars, chips and cards',
                  icon: Icons.dashboard,
                  children: [
                    _buildAvatarSection(),
                    const SizedBox(height: 20),
                    _buildChipBadgeSection(),
                    const SizedBox(height: 20),
                    _buildCardSection(),
                  ],
                ),

                _buildSection(
                  context,
                  title: 'Feedback & Progress',
                  subtitle: 'Progress, dialogs and notifications',
                  icon: Icons.feedback,
                  children: [
                    _buildProgressSection(),
                    const SizedBox(height: 20),
                    _buildPopupDialogSection(),
                    const SizedBox(height: 20),
                    _buildSnackbarSection(),
                  ],
                ),

                _buildSection(
                  context,
                  title: 'Gradients',
                  subtitle: 'Available gradient tokens',
                  icon: Icons.color_lens,
                  children: [buildGradientPreview()],
                ),

                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /* =========================================================
     SECTION — compact editorial header inside glass panel
  ========================================================= */

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Widget> children,
  }) {
    final isDark = AppColors.isDarkMode(context);

    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
      child: _GlassPanel(
        isDark: isDark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row: icon chip, then stacked title + subtitle
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _iconChip(context, icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.4,
                          color: AppColors.onSurfaceVariant(
                            context,
                          ).withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.onSurfaceVariant(
                            context,
                          ).withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _iconChip(BuildContext context, IconData icon) {
    final isDark = AppColors.isDarkMode(context);
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : AppColors.primary(context).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.10)
              : AppColors.primary(context).withValues(alpha: 0.15),
          width: 0.8,
        ),
      ),
      child: Icon(
        icon,
        size: 16,
        color: isDark
            ? Colors.white.withValues(alpha: 0.75)
            : AppColors.primary(context),
      ),
    );
  }

  /* =========================================================
     THEME CONTROLS
  ========================================================= */

  Widget _buildThemeModeSection() {
    return _buildControlGroup(
      title: 'Theme Mode',
      description: 'Set light, dark, or system theme',
      child: Obx(() {
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _buildThemeModeOption(
              'Light',
              ThemeMode.light,
              Icons.light_mode_outlined,
              description: 'Bright theme',
              isSelected: themeController.isThemeModeSelected(ThemeMode.light),
              onTap: () => themeController.changeThemeMode(ThemeMode.light),
            ),
            _buildThemeModeOption(
              'Dark',
              ThemeMode.dark,
              Icons.dark_mode_outlined,
              description: 'Dark theme',
              isSelected: themeController.isThemeModeSelected(ThemeMode.dark),
              onTap: () => themeController.changeThemeMode(ThemeMode.dark),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildColorSchemeSection() {
    final colors = [
      const Color(0xFF0067fe),
      BaseColors.red500,
      BaseColors.orange500,
      BaseColors.yellow500,
      BaseColors.green500,
      BaseColors.blue500,
      BaseColors.purple500,
      BaseColors.pink500,
      BaseColors.teal500,
    ];

    return _buildControlGroup(
      title: 'Primary Color',
      description: 'Choose your primary brand color',
      child: Obx(() {
        final selectedColor = themeController.config.primaryColor;

        return Column(
          children: [
            Wrap(
              spacing: 2,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: colors.map((color) {
                final isSelected = selectedColor.toARGB32() == color.toARGB32();
                return _buildColorOption(
                  color,
                  isSelected: isSelected,
                  onTap: () => themeController.changePrimaryColor(color),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            AppText.bodyMedium('Selected: ${_colorName(selectedColor)}'),
          ],
        );
      }),
    );
  }

  /* =========================================================
     COMPONENT SECTIONS
  ========================================================= */

  Widget _buildButtonsSection() {
    return _buildComponentGroup(
      title: 'Buttons',
      description: 'Different button styles and states',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildComponentSubtitle('Filled'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              AppButton(
                label: 'Large',
                onPressed: () {},
                size: AppButtonSize.large,
                gradient: AppGradients.carbonFiber,
              ),
              AppButton(
                label: 'Medium',
                onPressed: () {},
                size: AppButtonSize.medium,
              ),
              AppButton(
                label: 'Small',
                onPressed: () {},
                size: AppButtonSize.small,
              ),
              AppButton(label: 'Disabled', onPressed: null),
              AppButton(label: 'Loading', onPressed: () {}, isLoading: true),
            ],
          ),
          const SizedBox(height: 18),

          _buildComponentSubtitle('Variants'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              AppButton(
                label: 'Outlined',
                onPressed: () {},
                variant: AppButtonVariant.outlined,
              ),
              AppButton(
                label: 'Clear',
                onPressed: () {},
                variant: AppButtonVariant.text,
              ),
              AppButton(
                label: 'Icon Left',
                onPressed: () {},
                leading: Icons.add,
              ),
              AppButton(
                label: 'Icon Right',
                onPressed: () {},
                trailing: Icons.arrow_forward,
              ),
              AppButton(icon: Icons.favorite, onPressed: () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextFieldsSection() {
    return _buildComponentGroup(
      title: 'Text Fields',
      description: 'Various text input styles',
      child: Column(
        children: [
          AppTextField(
            label: 'Standard Field',
            hintText: 'Enter text here...',
            onChanged: (value) {},
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'With Icons',
            hintText: 'With prefix and suffix icons',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: const Icon(Icons.clear),
            onSuffixIconPressed: () {},
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Required Field',
            hintText: 'This field is required',
            isRequired: true,
            helperText: 'This is a helper text',
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Disabled Field',
            hintText: 'Disabled input',
            enabled: false,
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionControlsSection() {
    return _buildComponentGroup(
      title: 'Selection Controls',
      description: 'Checkboxes and toggle switches',
      child: Column(
        children: [
          _buildComponentSubtitle('Checkboxes'),
          Column(
            children: [
              AppCheckbox(
                value: _checkboxValue,
                onChanged: (value) => setState(() => _checkboxValue = value),
                label: 'Standard Checkbox',
              ),
              const SizedBox(height: 12),
              AppCheckbox(
                value: true,
                onChanged: null,
                label: 'Disabled Checked',
                enabled: false,
              ),
              const SizedBox(height: 12),
              AppCheckbox(
                value: false,
                onChanged: (value) {},
                label: 'Error State',
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildComponentSubtitle('Toggle Switches'),
          Column(
            children: [
              AppToggle(
                value: _toggleValue,
                onChanged: (value) => setState(() => _toggleValue = value),
                label: 'Standard Toggle',
              ),
              const SizedBox(height: 12),
              AppToggle(
                value: true,
                onChanged: null,
                label: 'Disabled Toggle',
                enabled: false,
              ),
              const SizedBox(height: 12),
              AppToggle(
                value: false,
                onChanged: (value) {},
                label: 'Error State',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarSection() {
    return _buildComponentGroup(
      title: 'Avatars',
      description: 'User avatar with different sizes and status',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            AppAvatar(size: AppAvatarSize.xl, source: 'XL'),
            const SizedBox(width: 16),
            AppAvatar(size: AppAvatarSize.lg, source: 'LG'),
            const SizedBox(width: 16),
            AppAvatar(size: AppAvatarSize.md, source: 'MD'),
            const SizedBox(width: 16),
            AppAvatar(size: AppAvatarSize.sm, source: 'SM'),
            const SizedBox(width: 16),
            AppAvatar(size: AppAvatarSize.xs, source: 'XS'),
            const SizedBox(width: 16),
            AppAvatar(
              size: AppAvatarSize.sm,
              source: Icons.person,
              isLoading: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChipBadgeSection() {
    return _buildComponentGroup(
      title: 'Chips & Badges',
      description: 'Status indicators and labels',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildComponentSubtitle('Chips'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppChip(label: 'Default'),
              AppChip(label: 'Success', color: AppColors.success(context)),
              AppChip(label: 'Error', color: AppColors.error(context)),
              AppChip(label: 'Warning', color: AppColors.warning(context)),
              AppChip(label: 'Info', color: AppColors.info(context)),
              AppChip(label: 'Outlined', variant: AppChipVariant.outline),
              AppChip(label: 'Soft', variant: AppChipVariant.soft),
              AppChip(label: 'With Icon', leading: Icons.star),
              AppChip(label: 'Closable', showClose: true, onClose: () {}),
            ],
          ),
          const SizedBox(height: 20),

          _buildComponentSubtitle('Badges'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              AppChip(label: '3', isPill: true),
              AppChip(
                label: 'Success',
                color: AppColors.success(context),
                variant: AppChipVariant.soft,
                isPill: true,
              ),
              AppChip(
                label: 'Error',
                color: AppColors.error(context),
                variant: AppChipVariant.outline,
                isPill: true,
              ),
              AppChip(label: '12+', isPill: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardSection() {
    return _buildComponentGroup(
      title: 'Cards',
      description: 'Card components with different layouts',
      child: Column(
        children: [
          AppCard(
            title: 'Standard Card',
            subtitle: 'With subtitle and trailing icon',
            trailing: IconButton(onPressed: () {}, icon: Icon(Icons.more_vert)),
            child: AppText.bodyMedium(
              'This is the content area of the card showing various text and information.',
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            leading: Icons.info,
            title: 'Card with Icon',
            subtitle: 'Leading icon example',
          ),
          const SizedBox(height: 12),
          AppCard(
            title: 'Expandable Card',
            subtitle: 'Click to expand/collapse content',
            isExpandable: true,
            isExpanded: false,
            onExpansionChanged: () {},
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: AppText.bodyMedium(
                'Expanded content goes here with more detailed information about the topic.',
                color: AppColors.onSurfaceVariant(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return _buildComponentGroup(
      title: 'Progress Indicators',
      description: 'Loading and progress visualization',
      child: Column(
        children: [
          _buildComponentSubtitle('Circular'),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              AppCircularProgress(value: 0.7, size: 60, showPercentage: true),
              AppCircularProgress(
                variant: AppCircularProgressVariant.indeterminate,
                size: 60,
              ),
              AppCircularProgress(
                value: 0.4,
                size: 60,
                showPercentage: true,
                label: 'Storage',
              ),
            ],
          ),
          const SizedBox(height: 24),

          _buildComponentSubtitle('Linear'),
          Column(
            children: [
              AppProgressBar(
                value: _progressValue,
                showLabel: true,
                showPercentage: true,
                labelText: 'Loading Progress',
              ),
              const SizedBox(height: 16),
              AppProgressBar(
                variant: AppProgressBarVariant.indeterminate,
                labelText: 'Indeterminate Progress',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPopupDialogSection() {
    return _buildComponentGroup(
      title: 'Dialogs & Popups',
      description: 'Modal dialogs and popup messages',
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          AppButton(
            label: 'Info Dialog',
            onPressed: () {
              AppDialog.showInfo(
                context: context,
                title: 'Information',
                content: 'This is an informational message.',
              );
            },
          ),
          AppButton(
            label: 'Success Dialog',
            onPressed: () {
              AppDialog.showSuccess(
                context: context,
                title: 'Success!',
                content: 'Operation completed successfully.',
              );
            },
          ),
          AppButton(
            label: 'Error Dialog',
            onPressed: () {
              AppDialog.showError(
                context: context,
                title: 'Error',
                content: 'Something went wrong. Please try again.',
              );
            },
          ),
          AppButton(
            label: 'Warning Dialog',
            onPressed: () {
              AppDialog.showWarning(
                context: context,
                title: 'Warning',
                content: 'This action cannot be undone.',
              );
            },
          ),
          AppButton(
            label: 'Confirmation',
            onPressed: () {
              AppDialog.showDestructiveConfirm(
                context: context,
                title: 'Confirm Action',
                content: 'Are you sure you want to proceed?',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSnackbarSection() {
    return _buildComponentGroup(
      title: 'Snackbars & Toasts',
      description: 'Temporary notification messages',
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          AppButton(
            onPressed: () {
              AppSnackBar.showSuccess(
                'Your changes have been saved successfully!',
              );
            },
            label: 'Success',
            variant: AppButtonVariant.filled,
          ),
          AppButton(
            onPressed: () {
              AppSnackBar.showError(
                'Failed to upload file. Please check your connection.',
                title: 'Upload Failed',
              );
            },
            label: 'Error',
            variant: AppButtonVariant.filled,
          ),
          AppButton(
            onPressed: () {
              AppSnackBar.showToast(
                'Session will expire in 5 minutes',
                color: AppColors.warning(context),
              );
            },
            label: 'Warning Toast',
            variant: AppButtonVariant.outlined,
          ),
          AppButton(
            onPressed: () {
              AppSnackBar.showInfo(
                'Your profile has been updated',
                title: 'Profile Updated',
              );
            },
            label: 'Info Alert',
            variant: AppButtonVariant.filled,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownsSection() {
    final items = ['Option 1', 'Option 2', 'Option 3', 'Option 4'];

    return _buildComponentGroup(
      title: 'Dropdowns & Pickers',
      description: 'Selection components and date/time pickers',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildComponentSubtitle('Dropdowns'),
          AppDropdown<String>(
            label: 'Single Select (General)',
            items: items,
            labelBuilder: (item) => item,
            initialValue: _dropdownValue,
            onChanged: (value) => setState(() => _dropdownValue = value),
            hintText: 'Select an option',
          ),
          const SizedBox(height: 12),
          AppDropdown<String>(
            label: 'Multi-Select (General)',
            items: items,
            labelBuilder: (item) => item,
            isMultiSelect: true,
            initialValue: _multiSelectValues,
            onChanged: (value) => setState(() {
              if (value is List<String>) {
                _multiSelectValues.clear();
                _multiSelectValues.addAll(value);
              }
            }),
            hintText: 'Select multiple options',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const AppText.bodyMedium('Filter Dropdown: '),
              const SizedBox(width: 8),
              AppDropdown<String>(
                label: 'Filter Style',
                items: items,
                labelBuilder: (item) => item,
                isFilterChip: true,
                initialValue: _dropdownFilterValue,
                onChanged: (value) =>
                    setState(() => _dropdownFilterValue = value),
                hintText: 'Filter Option',
              ),
            ],
          ),
          const SizedBox(height: 22),

          _buildComponentSubtitle('Date & Time Pickers'),
          AppDatePicker(
            label: "Standard Date Picker",
            hintText: "Select Date",
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            value: _selectedDate,
            onChanged: (d) => setState(() => _selectedDate = d),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const AppText.bodyMedium('Filter Date Picker: '),
              const SizedBox(width: 8),
              AppDatePicker(
                label: "Filter Date",
                hintText: "Select Date",
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                isFilterChip: true,
                value: _selectedFilterDate,
                onChanged: (d) => setState(() => _selectedFilterDate = d),
              ),
            ],
          ),
          const SizedBox(height: 22),
          AppTimePicker(
            label: "Standard Time Picker",
            hintText: "Select Time",
            value: _selectedTime,
            onChanged: (val) => setState(() => _selectedTime = val),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const AppText.bodyMedium('Filter Time Picker: '),
              const SizedBox(width: 8),
              AppTimePicker(
                label: "Filter Time",
                hintText: "Select Time",
                isFilterChip: true,
                value: _selectedFilterTime,
                onChanged: (val) => setState(() => _selectedFilterTime = val),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /* =========================================================
     HELPERS
  ========================================================= */

  Widget _buildControlGroup({
    required String title,
    required String description,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface(context),
            letterSpacing: -0.1,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          description,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w400,
            color: AppColors.onSurfaceVariant(context).withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 14),
        child,
      ],
    );
  }

  Widget _buildComponentGroup({
    required String title,
    required String description,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface(context),
            letterSpacing: -0.1,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          description,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w400,
            color: AppColors.onSurfaceVariant(context).withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 14),
        child,
      ],
    );
  }

  Widget _buildComponentSubtitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: AppColors.onSurfaceVariant(context).withValues(alpha: 0.65),
        ),
      ),
    );
  }

  Widget _buildThemeModeOption(
    String title,
    ThemeMode mode,
    IconData icon, {
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = AppColors.isDarkMode(context);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: 128,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary(context).withValues(alpha: 0.14)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : AppColors.surfaceContainerHighest(context)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primary(context).withValues(alpha: 0.55)
                : (isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : AppColors.outlineVariant(context)),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 26,
              color: isSelected
                  ? AppColors.primary(context)
                  : AppColors.onSurfaceVariant(context),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? AppColors.primary(context)
                    : AppColors.onSurface(context),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.onSurfaceVariant(
                  context,
                ).withValues(alpha: isSelected ? 0.8 : 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorOption(
    Color color, {
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? Colors.white : Colors.transparent,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.45),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: isSelected
            ? const Icon(Icons.check, color: Colors.white, size: 20)
            : null,
      ),
    );
  }

  String _colorName(Color color) {
    if (color == Colors.blue) return 'Blue';
    if (color == Colors.green) return 'Green';
    if (color == Colors.orange) return 'Orange';
    if (color == Colors.purple) return 'Purple';
    if (color == Colors.red) return 'Red';
    if (color == Colors.teal) return 'Teal';
    if (color == Colors.pink) return 'Pink';
    if (color == Colors.cyan) return 'Cyan';
    return 'Custom';
  }

  /* =========================================================
     GRADIENT PREVIEW
  ========================================================= */

  Widget buildGradientPreview() {
    final List<MapEntry<String, Gradient>> gradients = [
      const MapEntry('Rose Gold', AppGradients.roseGold),
      const MapEntry('Gold Leaf', AppGradients.goldLeaf),
      const MapEntry('Cosmic Pop', AppGradients.cosmicPop),
      const MapEntry('Sunrise', AppGradients.sunrise),
      const MapEntry('Coral Dream', AppGradients.coralDream),
      const MapEntry('Sunset Glow', AppGradients.sunsetGlow),
      const MapEntry('Golden Hour', AppGradients.goldenHour),
      const MapEntry('Peach Blossom', AppGradients.peachBlossom),
      const MapEntry('Fresh Green', AppGradients.freshGreen),
      const MapEntry('Digital Dream', AppGradients.digitalDream),
      const MapEntry('Midnight Blue', AppGradients.midnightBlue),
      const MapEntry('Forest Canopy', AppGradients.forestCanopy),
      const MapEntry('Terracotta', AppGradients.terracotta),
      const MapEntry('Bronze Age', AppGradients.bronzeAge),
      const MapEntry('Velvet Night', AppGradients.velvetNight),
      const MapEntry('Burgundy Velvet', AppGradients.burgundyVelvet),
      const MapEntry('Deep Ocean', AppGradients.deepOcean),
      const MapEntry('Noir Classic', AppGradients.noirClassic),
      const MapEntry('Indigo Night', AppGradients.indigoNight),
      const MapEntry('Dark Amber', AppGradients.darkAmber),
      const MapEntry('Royal Plum', AppGradients.royalPlum),
      const MapEntry('Stormy Sky', AppGradients.stormySky),
      const MapEntry('Vintage Wine', AppGradients.vintageWine),
      const MapEntry('Autumn Ember', AppGradients.autumnEmber),
      const MapEntry('Carbon Fiber', AppGradients.carbonFiber),
      const MapEntry('Grapefruit', AppGradients.grapefruit),
      const MapEntry('Mint Chocolate', AppGradients.mintChocolate),
      const MapEntry('Digital Purple', AppGradients.digitalPurple),
      const MapEntry('Ocean Depths', AppGradients.oceanDepths),
      const MapEntry('Arctic Blue', AppGradients.arcticBlue),
    ];

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: gradients.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 138,
      ),
      itemBuilder: (context, index) {
        final item = gradients[index];

        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: item.value,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.12),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.32),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getCategory(index),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        item.key,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                          shadows: [
                            Shadow(
                              color: Colors.black45,
                              blurRadius: 8,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: _getGradientColors(item.value)
                            .take(3)
                            .map(
                              (color) => Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.only(right: 4),
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.3),
                                    width: 0.5,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getCategory(int index) {
    if (index < 10) return 'LIGHT';
    if (index < 20) return 'DARK';
    return 'MATURE';
  }

  List<Color> _getGradientColors(Gradient gradient) {
    if (gradient is LinearGradient) return gradient.colors;
    if (gradient is RadialGradient) return gradient.colors;
    if (gradient is SweepGradient) return gradient.colors;
    return [];
  }
}

/* =========================================================
   GLASS PANEL — restrained frosted glass
========================================================= */

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child, required this.isDark});

  final Widget child;
  final bool isDark;

  static const double _blur = 24;
  static const double _tintOpacity = 0.14;
  static const double _borderTop = 0.16;
  static const double _borderBottom = 0.03;
  static const double _innerHighlight = 0.08;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);

    if (!isDark) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          borderRadius: radius,
          border: Border.all(
            color: AppColors.outlineVariant(context).withValues(alpha: 0.5),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: child,
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          // Single deep shadow — quiet elevation
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.40),
            blurRadius: 28,
            offset: const Offset(0, 14),
            spreadRadius: -6,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            // 1) Backdrop blur
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: _blur, sigmaY: _blur),
                child: const SizedBox.expand(),
              ),
            ),

            // 2) Translucent navy tint — no bright sheen, just a hair of gradient
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(
                    0xFF0B1626,
                  ).withValues(alpha: _tintOpacity),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.03),
                      Colors.white.withValues(alpha: 0.0),
                      Colors.black.withValues(alpha: 0.04),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),

            // 3) Hairline gradient border + inner top highlight
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _GlassEdgePainter(
                    radius: radius,
                    borderTop: _borderTop,
                    borderBottom: _borderBottom,
                    innerHighlight: _innerHighlight,
                  ),
                ),
              ),
            ),

            // 4) Content
            Padding(padding: const EdgeInsets.all(20), child: child),
          ],
        ),
      ),
    );
  }
}

class _GlassEdgePainter extends CustomPainter {
  _GlassEdgePainter({
    required this.radius,
    required this.borderTop,
    required this.borderBottom,
    required this.innerHighlight,
  });

  final BorderRadius radius;
  final double borderTop;
  final double borderBottom;
  final double innerHighlight;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = radius.toRRect(Offset.zero & size);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: borderTop),
          Colors.white.withValues(alpha: borderBottom),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawRRect(rrect.deflate(0.5), borderPaint);

    final innerRrect = rrect.deflate(1.5);
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: innerHighlight),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.30],
      ).createShader(Offset.zero & size);

    canvas.drawRRect(innerRrect, innerPaint);
  }

  @override
  bool shouldRepaint(covariant _GlassEdgePainter old) {
    return old.radius != radius ||
        old.borderTop != borderTop ||
        old.borderBottom != borderBottom ||
        old.innerHighlight != innerHighlight;
  }
}
