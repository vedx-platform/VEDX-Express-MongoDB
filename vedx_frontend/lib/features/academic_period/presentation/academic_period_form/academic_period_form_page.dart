import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_form/academic_period_form_controller.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/form/form_fields_config.dart';
import 'package:vedx_frontend/shared/form/form_section.dart';
import 'package:vedx_frontend/shared/widgets/generic_form_page.dart';

class AcademicPeriodFormPage extends GetView<AcademicPeriodFormController> {
  const AcademicPeriodFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loading.value ||
          (controller.isEdit && controller.academicPeriod.value == null)) {
        return const AppScaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      return AppGenericFormPage(
        title: controller.isEdit
            ? 'Edit Academic Period'
            : 'Create Academic Period',
        initialValues: _getInitialValues(),
        onSubmit: controller.submit,
        sections: _buildSections(),
      );
    });
  }

  Map<String, dynamic> _getInitialValues() {
    final values = controller.academicPeriod.value?.toFormMap() ?? {};
    if (values['organization'] == null &&
        controller.currentOrganization.value != null) {
      values['organization'] = controller.currentOrganization.value;
    }
    return values;
  }

  List<FormSection> _buildSections() {
    return [
      FormSection(
        title: 'Academic Period Details',
        description:
            'Configure period name, organization, and start/end dates.',
        fields: [
          AppTextFieldConfig(
            name: 'name',
            label: 'Period Name',
            hintText: 'e.g. 2026 Intake, JEE 2027',
            isRequired: true,
            maxLength: 100,
            validator: FormBuilderValidators.minLength(
              2,
              errorText: 'Period name must be at least 2 characters',
              checkNullOrEmpty: false,
            ),
          ),
          AppDropdownFieldConfig<OrganizationMiniModel>(
            name: 'organization',
            label: 'Organization',
            fetcher: controller.hasSystemScope
                ? controller.fetchOrganizations
                : null,
            items: controller.hasSystemScope
                ? null
                : (controller.currentOrganization.value != null
                      ? [controller.currentOrganization.value!]
                      : const []),
            labelBuilder: (e) => e.name,
            descriptionBuilder: (e) => 'Code: ${e.code}',
            leadingBuilder: (e) => e.logoUrl,
            isRequired: true,
            enabled: !controller.isEdit,
          ),
          AppDateFieldConfig(
            name: 'startDate',
            label: 'Start Date',
            isRequired: true,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          ),
          AppDateFieldConfig(
            name: 'endDate',
            label: 'End Date',
            isRequired: true,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          ),
        ],
      ),
    ];
  }
}
