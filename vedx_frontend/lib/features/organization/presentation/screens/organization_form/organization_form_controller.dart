import 'package:get/get.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_full_model.dart';
import 'package:vedx_frontend/features/organization/data/requests/create_organization_request.dart';
import 'package:vedx_frontend/features/organization/data/requests/update_organization_request.dart';
import 'package:vedx_frontend/features/organization/domain/repositories/i_organization_repository.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

class OrganizationFormController extends GetxController {
  final String? organizationId;

  OrganizationFormController({this.organizationId});

  final IOrganizationRepository _repo = Get.find<IOrganizationRepository>();

  final Rxn<OrganizationFullModel> organization = Rxn<OrganizationFullModel>();
  final RxBool isLoading = false.obs;

  bool get isEdit => organizationId != null;

  @override
  void onInit() {
    super.onInit();
    if (isEdit) _loadOrganization();
  }

  Future<void> _loadOrganization() async {
    isLoading.value = true;
    try {
      final model = await _repo.getById(organizationId!);
      if (model == null) {
        AppSnackBar.showError('Organization not found.');
        Get.back();
        return;
      }
      organization.value = model;
    } catch (e) {
      AppSnackBar.showError('Failed to load organization: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<ApiResponse> submit(Map<String, dynamic> values) async {
    ApiResponse res;

    if (isEdit) {
      final request = UpdateOrganizationRequest.fromForm(values);
      final validationError = request.validate();
      if (validationError != null) {
        AppSnackBar.showError(validationError);
        return ApiResponse.error(message: validationError, statusCode: 400);
      }
      res = await _repo.update(organizationId!, request);
    } else {
      final request = CreateOrganizationRequest.fromForm(values);
      final validationError = request.validate();
      if (validationError != null) {
        AppSnackBar.showError(validationError);
        return ApiResponse.error(message: validationError, statusCode: 400);
      }
      res = await _repo.create(request);
    }

    if (res.success) {
      return ApiResponse.success(
        message: isEdit
            ? 'Organization updated successfully.'
            : 'Organization created successfully.',
        statusCode: res.statusCode,
        data: res.data,
      );
    }

    return res;
  }
}
