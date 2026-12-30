import 'package:get/get.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/core/services/permission_service.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_full_model.dart';
import 'package:vedx_frontend/features/campus/data/requests/create_campus_request.dart';
import 'package:vedx_frontend/features/campus/data/requests/update_campus_request.dart';
import 'package:vedx_frontend/features/campus/domain/repositories/i_campus_repository.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/organization/domain/repositories/i_organization_repository.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/data/models/permission_scope.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/enums/sort_order_enum.dart';

class CampusFormController extends GetxController {
  final String? campusId;

  CampusFormController({this.campusId});

  final ICampusRepository _repo = Get.find<ICampusRepository>();
  final IOrganizationRepository _organizationRepo = Get.find<IOrganizationRepository>();

  final Rxn<CampusFullModel> campus = Rxn<CampusFullModel>();
  final Rxn<OrganizationMiniModel> currentOrganization =
      Rxn<OrganizationMiniModel>();
  final RxBool loading = false.obs;

  bool get isEdit => campusId != null;
  bool get hasSystemScope =>
      PermissionService.to.getScope(Permission.campusCreate) == Scope.system;

  @override
  void onInit() {
    super.onInit();
    _loadData();
  }

  Future<void> _loadData() async {
    loading.value = true;
    try {
      if (isEdit) {
        final model = await _repo.getById(campusId!);
        if (model == null) {
          AppSnackBar.showError('Campus not found.');
          Get.back();
          return;
        }
        campus.value = model;
      }

      if (!hasSystemScope) {
        final activeOrganizationId = AuthStorage.activeOrganizationId;
        if (activeOrganizationId != null) {
          final organization = await _organizationRepo.getMiniById(activeOrganizationId);
          if (organization != null) {
            currentOrganization.value = organization;
          }
        }
      }
    } catch (e) {
      AppSnackBar.showError('Failed to load campus form data: $e');
    } finally {
      loading.value = false;
    }
  }

  Future<PaginatedResponse<OrganizationMiniModel>> fetchOrganizations({
    String? cursor,
    String? search,
    Map<String, dynamic>? filters,
    SortOrder? sortOrder,
  }) {
    return _organizationRepo.listMini(
      cursor: cursor,
      search: search,
      filters: filters,
      sortOrder: sortOrder,
    );
  }

  Future<ApiResponse> submit(Map<String, dynamic> values) async {
    ApiResponse res;

    if (isEdit) {
      final request = UpdateCampusRequest.fromForm(values);
      final validationError = request.validate();
      if (validationError != null) {
        AppSnackBar.showError(validationError);
        return ApiResponse.error(message: validationError, statusCode: 400);
      }
      res = await _repo.update(campusId!, request);
    } else {
      final request = CreateCampusRequest.fromForm(values);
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
            ? 'Campus updated successfully.'
            : 'Campus created successfully.',
        statusCode: res.statusCode,
        data: res.data,
      );
    }

    return res;
  }
}
