// organization_form_page.dart
import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_purpose.dart';
import 'package:vedx_frontend/features/organization/data/enums/delivery_mode_enum.dart';
import 'package:vedx_frontend/features/organization/data/enums/organization_type_enum.dart';
import 'package:vedx_frontend/features/organization/presentation/screens/organization_form/organization_form_controller.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/form/form_fields_config.dart';
import 'package:vedx_frontend/shared/form/form_section.dart';
import 'package:vedx_frontend/shared/widgets/generic_form_page.dart';

class OrganizationFormPage extends GetView<OrganizationFormController> {
  const OrganizationFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isEdit && controller.organization.value == null) {
        return const AppScaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      return AppGenericFormPage(
        title: controller.isEdit ? 'Edit Organization' : 'Create Organization',
        initialValues: controller.organization.value?.toFormMap(),
        onSubmit: controller.submit,
        sections: _buildSections(),
      );
    });
  }

  List<FormSection> _buildSections() {
    return [
      /* ═══════════════════════════════════════════════════
         1. BASIC INFORMATION
      ═══════════════════════════════════════════════════ */
      FormSection(
        title: 'Basic Information',
        description: 'Provide basic information about the organization.',
        fields: [
          AppTextFieldConfig(
            name: 'name',
            label: 'Organization Name',
            hintText: 'e.g. Sunrise International School',
            isRequired: true,
            maxLength: 100,
            validator: FormBuilderValidators.minLength(
              2,
              errorText: 'Organization name must be at least 2 characters',
              checkNullOrEmpty: false,
            ),
          ),
          AppDropdownFieldConfig<OrganizationType>(
            name: 'type',
            label: 'Organization Type',
            items: OrganizationType.values,
            labelBuilder: (e) => e.label,
            descriptionBuilder: (e) => e.description,
            leadingBuilder: (e) => e.icon,
            isRequired: true,
          ),
          AppDropdownFieldConfig<DeliveryMode>(
            name: 'deliveryMode',
            label: 'Delivery Mode',
            items: DeliveryMode.values,
            labelBuilder: (e) => e.label,
            descriptionBuilder: (e) => e.description,
            leadingBuilder: (e) => e.icon,
            isRequired: true,
          ),
          AppDateFieldConfig(
            name: 'establishedAt',
            label: 'Established Date',
            hintText: 'Select establishment date',
            firstDate: DateTime(1800),
            lastDate: DateTime.now(),
          ),
          AppTextFieldConfig(
            name: 'description',
            label: 'Description',
            hintText: 'Describe the organization...',
            maxLines: 4,
            maxLength: 500,
          ),
          AppTextFieldConfig(
            name: 'tagline',
            label: 'Tagline',
            hintText: 'Short slogan or motto',
            maxLength: 150,
          ),
        ],
      ),

      /* ═══════════════════════════════════════════════════
         2. MEDIA
      ═══════════════════════════════════════════════════ */
      FormSection(
        title: 'Media',
        description: 'Upload organization logos and cover images.',
        fields: [
          AppFilePickerFieldConfig(
            name: 'logo',
            label: 'Organization Logo',
            purpose: FilePurpose.organizationLogo,
            isMulti: false,
            isRequired: false,
          ),
          AppFilePickerFieldConfig(
            name: 'coverImages',
            label: 'Cover Images',
            purpose: FilePurpose.organizationCover,
            isMulti: true,
          ),
        ],
      ),
    ];
  }
}
