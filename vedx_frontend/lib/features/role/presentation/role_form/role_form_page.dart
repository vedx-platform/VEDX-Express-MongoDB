import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/role/data/enums/membership_role.dart';
import 'package:vedx_frontend/features/role/presentation/role_form/role_form_controller.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/form/form_fields_config.dart';
import 'package:vedx_frontend/shared/form/form_section.dart';
import 'package:vedx_frontend/shared/widgets/generic_form_page.dart';

class RoleFormPage extends GetView<RoleFormController> {
  const RoleFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loading.value ||
          (controller.isEdit && controller.role.value == null)) {
        return const AppScaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      return AppGenericFormPage(
        title: controller.isEdit ? 'Edit Role' : 'Create Role',
        initialValues: _getInitialValues(),
        onSubmit: controller.submit,
        onValuesChanged: controller.isEdit ? null : _onValuesChanged,
        sections: _buildSections(),
      );
    });
  }

  /// When the user picks a category on the create form, seed the permissions
  /// field with the template defaults for that role category.
  void _onValuesChanged(
    Map<String, dynamic> values,
    void Function(String key, dynamic value) setValue,
  ) {
    final category = values['category'];
    if (category is! MembershipRole) return;

    // Only seed when category just changed and permissions are still empty
    // (avoid overwriting deliberate manual edits)
    final currentPerms = values['permissions'];
    if (currentPerms != null && (currentPerms as List).isNotEmpty) return;

    final templatePerms = category.templatePermissions;
    if (templatePerms.isNotEmpty) {
      setValue('permissions', templatePerms);
    }
  }

  Map<String, dynamic> _getInitialValues() {
    final values = controller.role.value?.toFormMap() ?? {};
    if (controller.isEdit) {
      values['updateExistingMemberships'] = false;
    } else if (!controller.hasSystemScope &&
        controller.currentOrganization.value != null) {
      values['organization'] = controller.currentOrganization.value;
    }
    return values;
  }

  List<FormSection> _buildSections() {
    return [
      FormSection(
        title: 'Basic Information',
        description: 'Set basic role details, category, and attendance status.',
        fields: [
          AppTextFieldConfig(
            name: 'name',
            label: 'Role Name',
            hintText: 'e.g. Senior Teacher',
            isRequired: true,
            maxLength: 100,
            validator: FormBuilderValidators.minLength(
              2,
              errorText: 'Role name must be at least 2 characters',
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
          AppDropdownFieldConfig<MembershipRole>(
            name: 'category',
            label: 'Role Category',
            items: MembershipRole.values,
            labelBuilder: (e) => e.label,
            descriptionBuilder: (e) => e.description,
            leadingBuilder: (e) => e.icon,
            isRequired: true,
            enabled: !controller.isEdit,
          ),
          AppTextFieldConfig(
            name: 'description',
            label: 'Description',
            hintText: 'Describe responsibilities of this role...',
            maxLines: 3,
            maxLength: 500,
          ),
          AppSwitchFieldConfig(
            name: 'attendanceRequired',
            label: 'Attendance Required',
          ),
        ],
      ),
      FormSection(
        title: 'Security Permissions',
        description: 'Assign security access permissions for this role.',
        fields: [
          AppDropdownFieldConfig<Permission>(
            name: 'permissions',
            label: 'Assign Permissions',
            items: Permission.values,
            labelBuilder: (e) => '[${e.module.label}] ${e.label}',
            descriptionBuilder: (e) => e.description,
            leadingBuilder: (e) => e.icon,
            isMultiSelect: true,
          ),
          if (controller.isEdit)
            const AppSwitchFieldConfig(
              name: 'updateExistingMemberships',
              label: 'Reset and apply updates to active memberships',
            ),
        ],
      ),
    ];
  }
}
