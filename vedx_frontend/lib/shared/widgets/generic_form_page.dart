import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/durations.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/shadow.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/circular_progress.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/form/app_form_controller.dart';
import 'package:vedx_frontend/shared/form/form_section.dart';
import 'package:vedx_frontend/shared/utils/app_logger.dart';
import 'package:vedx_frontend/shared/utils/navigation_utils.dart';
import 'package:vedx_frontend/shared/widgets/full_screen_loading.dart';
import 'package:vedx_frontend/shared/widgets/glass.dart';

// ════════════════════════════════════════════════════════════════════
//  AppGenericFormPage — public widget interface
// ════════════════════════════════════════════════════════════════════

/// A reusable generic form page that supports both single-page and multi-step forms.
/// Handles form validation, file uploads, and progressive disclosure through sections.
class AppGenericFormPage extends StatefulWidget {
  final String title;
  final List<FormSection> sections;
  final Map<String, dynamic>? initialValues;
  final Future<ApiResponse> Function(Map<String, dynamic>) onSubmit;

  /// Called when any field value changes.
  /// [values] is the current form state.
  /// [setValue] can be used to programmatically update other fields with
  /// proper reactivity (e.g., syncing address fields).
  final void Function(
    Map<String, dynamic> values,
    void Function(String key, dynamic value) setValue,
  )?
  onValuesChanged;
  final bool isGoBack;

  const AppGenericFormPage({
    super.key,
    required this.title,
    required this.sections,
    required this.onSubmit,
    this.onValuesChanged,
    this.initialValues,
    this.isGoBack = true,
  });

  @override
  State<AppGenericFormPage> createState() => _AppGenericFormPageState();
}

// ════════════════════════════════════════════════════════════════════
//  _AppGenericFormPageState — composes UI and FormController
// ════════════════════════════════════════════════════════════════════

class _AppGenericFormPageState extends State<AppGenericFormPage> {
  late final AppFormController _formController;

  // ────────────────────────────────────────────────────────────
  // Stepper / Navigation State
  // ────────────────────────────────────────────────────────────

  /// Tracks the current step index in stepper mode
  final RxInt currentStep = 0.obs;
  final RxBool submitting = false.obs;

  /// Tracks the previous step to determine AnimatedSwitcher slide direction
  int _previousStep = 0;

  // ────────────────────────────────────────────────────────────
  // Form Configuration
  // ────────────────────────────────────────────────────────────

  /// Global keys for each section used for scroll targeting
  late List<GlobalKey> _sectionKeys;
  late List<GlobalKey<FormState>> _formKeys;

  // ────────────────────────────────────────────────────────────
  // Computed Properties
  // ────────────────────────────────────────────────────────────

  /// Returns true if form has multiple sections and should use stepper mode
  bool get _isStepper => widget.sections.length > 1;

  bool get _isEdit => widget.initialValues?.isNotEmpty ?? false;

  @override
  void initState() {
    super.initState();
    _formController = AppFormController(
      sections: widget.sections,
      initialValues: widget.initialValues,
      onValuesChanged: widget.onValuesChanged,
    );
    // Bind controller's lifecycle to the widget (using put/delete or just standard Init)
    // Since it's a GetxController, we can just call onInit manually if not injecting via Get.put
    _formController.onInit();
    _initializeFormKeys();
  }

  @override
  void dispose() {
    _formController.onClose();
    super.dispose();
  }

  @override
  void didUpdateWidget(AppGenericFormPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Ideally the controller should handle updates if sections/initialValues change.
    // For simplicity, we assume forms are mostly static once mounted.
    if (widget.sections.length != oldWidget.sections.length) {
      _initializeFormKeys();
    }
  }

  /// Initializes all form keys for scroll functionality
  void _initializeFormKeys() {
    // Create global keys for scroll-to-section functionality
    _sectionKeys = List.generate(
      widget.sections.length,
      (i) => GlobalKey(debugLabel: 'form_section_${widget.title}_$i'),
    );
    _formKeys = List.generate(
      widget.sections.length,
      (i) => GlobalKey<FormState>(debugLabel: 'form_state_${widget.title}_$i'),
    );
  }

  // ────────────────────────────────────────────────────────────
  // Navigation
  // ────────────────────────────────────────────────────────────

  /// Scrolls to a specific section with smooth animation
  void _scrollToSection(int index) {
    if (_isStepper) return;

    final ctx = _sectionKeys[index].currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
    );
  }

  /// Ensures a section is visible by scrolling to it
  void _ensureSectionVisible(int index) {
    _scrollToSection(index);
  }

  /// Advances to the next step in stepper mode after validation
  void _next() {
    final formState = _formKeys[currentStep.value].currentState;
    if (formState != null && formState.validate()) {
      formState.save();
      if (currentStep.value < widget.sections.length - 1) {
        currentStep.value = currentStep.value + 1;
        _scrollToSection(currentStep.value);
      }
    } else {
      _ensureSectionVisible(currentStep.value);
      AppSnackBar.showError("Please complete required fields correctly");
    }
  }

  /// Handles back navigation in stepper mode
  void _handleBackNavigation() {
    if (currentStep.value > 0) {
      currentStep.value = currentStep.value - 1;
      _scrollToSection(currentStep.value);
    }
  }

  /// Handles system back button or app bar back button
  Future<void> _handleSystemBack() async {
    final submissionData = _formController.buildSubmissionData();
    if (_formController.hasChanges(submissionData)) {
      final discard = await AppDialog.showDiscardChanges(context: context);
      if (discard == true && mounted) {
        NavigationUtils.pop(context);
      }
    } else {
      NavigationUtils.pop(context);
    }
  }

  // ────────────────────────────────────────────────────────────
  // Submission
  // ────────────────────────────────────────────────────────────

  /// Handles form submission: validates, builds data, checks changes, submits
  Future<void> _submit() async {
    if (submitting.value) return;

    bool allValid = true;
    for (int i = 0; i < _formKeys.length; i++) {
      final state = _formKeys[i].currentState;
      if (state != null && !state.validate()) {
        allValid = false;
        _ensureSectionVisible(i);
        break;
      }
    }

    if (!allValid) {
      AppSnackBar.showError("Please complete required fields correctly");
      return;
    }

    for (final key in _formKeys) {
      key.currentState?.save();
    }

    final submissionData = _formController.buildSubmissionData();

    if (_isEdit && !_formController.hasChanges(submissionData)) {
      AppSnackBar.showInfo("No changes detected");
      if (widget.isGoBack) {
        NavigationUtils.pop(context, false);
      }
      return;
    }

    AppFullScreenLoading.show(
      context: context,
      loadingText: _isEdit ? "Updating" : "Creating",
    );

    submitting.value = true;

    try {
      final response = await widget.onSubmit(submissionData);

      if (!response.success) {
        AppSnackBar.showError(response.message);
        return;
      }

      if (response.message.isNotEmpty) {
        AppSnackBar.showSuccess(response.message);
      }

      if (widget.isGoBack) {
        Get.back(result: true);
      }
    } catch (e, s) {
      AppSnackBar.showError(e.toString());
      AppLogger.error(s.toString());
    } finally {
      submitting.value = false;
      AppFullScreenLoading.hide();
    }
  }

  // ════════════════════════════════════════════════════════════
  // UI Builders
  // ════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleSystemBack();
      },
      child: AppScaffold(
        resizeToAvoidBottomInset: true,
        body: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Stack(
            children: [
              // 🔷 TOP GRADIENT BACKGROUND BANNER Shape
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  width: double.infinity,
                  height: MediaQuery.sizeOf(context).height,
                  decoration: BoxDecoration(color: AppColors.primary(context)),
                ),
              ),

              // 🔷 CONTENT WRAPPED IN SAFE AREA WITH FIXED HEADER ROW
              SafeArea(
                child: Column(
                  children: [
                    // Header Row containing Back Button and Title
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => _handleSystemBack(),
                            child: const GlassContainer(
                              padding: EdgeInsets.all(AppSpacing.sm + 2),
                              child: Icon(
                                Icons.arrow_back,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: AppText.titleLarge(
                              widget.title,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Scrollable content area containing the overlapping card
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: AppSpacing.md),
                                    AppCard(
                                      shadows: AppShadows.xl,
                                      borderRadius: AppRadius.xl,
                                      color: AppColors.surface(context),
                                      padding: const EdgeInsets.all(
                                        AppSpacing.xl,
                                      ),
                                      margin: const EdgeInsets.only(
                                        bottom: AppSpacing.xl,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _buildStepperHeader(),
                                          const SizedBox(height: AppSpacing.lg),
                                          _buildContent(),
                                          _buildFooter(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the stepper header with step dots and section info
  Widget _buildStepperHeader() {
    if (widget.sections.isEmpty) return const SizedBox.shrink();
    if (!_isStepper) {
      final section = widget.sections.first;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.headlineSmall(
                      section.title,
                      fontWeight: FontWeight.bold,
                    ),
                    if (section.description.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      AppText.labelMedium(
                        section.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        color: AppColors.onSurfaceVariant(context),
                        fontWeight: FontWeight.w400,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            height: 4,
            decoration: BoxDecoration(
              borderRadius: AppRadius.full,
              color: AppColors.primary(context).withValues(alpha: 0.4),
            ),
          ),
        ],
      );
    }

    return Obx(() {
      final currentIndex = currentStep.value;
      final totalSteps = widget.sections.length;
      final progress = totalSteps == 0 ? 0.0 : (currentIndex + 1) / totalSteps;
      final section = widget.sections[currentStep.value];

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  key: ValueKey(currentStep.value),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.headlineSmall(
                      section.title,
                      fontWeight: FontWeight.bold,
                    ),
                    if (section.description.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      AppText.labelMedium(
                        section.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        color: AppColors.onSurfaceVariant(context),
                        fontWeight: FontWeight.w400,
                      ),
                    ],
                  ],
                ),
              ),

              if (widget.sections.length > 1) ...[
                const SizedBox(width: AppSpacing.md),
                // Circular progress ring
                AppCircularProgress(
                  value: progress,
                  size: 48,
                  strokeWidth: 4,
                  color: AppColors.primary(context),
                  showPercentage: true,
                ),
              ],
            ],
          ),

          if (widget.sections.length > 1) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: List.generate(totalSteps, (i) {
                final isCompleted = i < currentIndex;
                final isCurrent = i == currentIndex;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxs,
                    ),
                    child: AnimatedContainer(
                      duration: AppDurations.medium,
                      curve: Curves.easeInOutCubic,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.full,
                        color: isCompleted
                            ? AppColors.primary(context)
                            : isCurrent
                            ? AppColors.primary(context).withValues(alpha: 0.6)
                            : AppColors.outlineVariant(context),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ],
      );
    });
  }

  /// Builds the main scrollable content area with sections
  Widget _buildContent() {
    if (!_isStepper) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(widget.sections.length, (sectionIndex) {
          final section = widget.sections[sectionIndex];
          return Column(
            key: _sectionKeys[sectionIndex],
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.sections.length > 1 && section.title.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                _buildSectionTitle(section, sectionIndex),
                const SizedBox(height: AppSpacing.md),
              ],
              _buildSectionFields(section, sectionIndex),
            ],
          );
        }),
      );
    }

    return Obx(() {
      final sectionIndex = currentStep.value;
      if (sectionIndex >= widget.sections.length) {
        return const SizedBox.shrink();
      }

      final isForward = sectionIndex >= _previousStep;

      // Update tracker AFTER computing direction, but outside build phase.
      if (sectionIndex != _previousStep) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _previousStep = sectionIndex;
        });
      }

      final section = widget.sections[sectionIndex];

      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final isEntering = child.key == ValueKey(sectionIndex);
          final beginOffset = isEntering
              ? Offset(isForward ? 1.0 : -1.0, 0.0)
              : Offset(isForward ? -1.0 : 1.0, 0.0);

          return SlideTransition(
            position: Tween<Offset>(
              begin: beginOffset,
              end: Offset.zero,
            ).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: Padding(
          key: ValueKey(sectionIndex),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: _buildSectionFields(section, sectionIndex),
        ),
      );
    });
  }

  /// Builds a section title header for single-page mode
  Widget _buildSectionTitle(FormSection section, int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.primary(context),
                borderRadius: AppRadius.full,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppText.titleLarge(
                section.title,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        if (section.description.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxs),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md),
            child: AppText.bodyMedium(
              section.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }

  /// Builds the list of form fields within a section.
  /// Uses Column instead of nested ListView to avoid shrinkWrap overhead.
  Widget _buildSectionFields(FormSection section, int index) {
    return Form(
      key: _formKeys[index],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: section.fields.map((element) {
          return element.build(_formController, sectionPrefix: section.prefix);
        }).toList(),
      ),
    );
  }

  /// Builds the footer with navigation buttons (Back/Next) and submit button
  Widget _buildFooter() {
    return Obx(() {
      final isLast =
          !_isStepper ||
          (widget.sections.isNotEmpty &&
              currentStep.value == widget.sections.length - 1);

      final buttonLabel = isLast ? (_isEdit ? "Update" : "Create") : "Next";

      return Row(
        children: [
          // ── Back button (stepper mode only, not on first step) ──
          if (_isStepper &&
              widget.sections.isNotEmpty &&
              currentStep.value != 0) ...[
            Expanded(
              child: AppButton(
                label: "Back",
                onPressed: _handleBackNavigation,
                variant: AppButtonVariant.outlined,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
          ],

          // ── Primary action button (Next/Submit) ──
          Expanded(
            child: AppButton(
              label: buttonLabel,
              isLoading: submitting.value,
              onPressed: submitting.value
                  ? null
                  : () => isLast ? _submit() : _next(),
              trailing: isLast ? null : Icons.arrow_forward_rounded,
              // Use warning color for update, primary for create
              color: _isEdit
                  ? AppColors.warning(context)
                  : AppColors.primary(context),
            ),
          ),
        ],
      );
    });
  }
}
