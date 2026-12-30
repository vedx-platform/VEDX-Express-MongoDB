import 'package:vedx_frontend/core/api/api_endpoints.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/core/repositories/base_repository.dart';
import 'package:vedx_frontend/features/user/data/models/user_full_model.dart';
import 'package:vedx_frontend/features/user/data/models/user_list_model.dart';
import 'package:vedx_frontend/features/user/data/models/user_mini_model.dart';
import 'package:vedx_frontend/features/user/domain/repositories/i_user_repository.dart';

class UserRepository extends BaseRepository implements IUserRepository {
  UserRepository({super.client});

  @override
  Future<PaginatedResponse<UserMiniModel>> listMini({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.users.listMini,
      queryParameters: queryParameters,
    );
    return PaginatedResponse.fromApi(response.data, UserMiniModel.fromJson);
  }

  @override
  Future<UserMiniModel?> getMiniById(String id) async {
    final response = await apiClient.get(ApiEndpoints.users.getMiniById(id));
    if (response.success && response.data != null) {
      return UserMiniModel.fromJson(response.data);
    }
    return null;
  }

  @override
  Future<Map<String, UserMiniModel>> getMiniByIds(List<String> ids) async {
    if (ids.isEmpty) return {};
    final response = await apiClient.get(ApiEndpoints.users.getMiniByIds(ids));
    final Map<String, UserMiniModel> resultMap = {};
    if (response.success && response.data != null) {
      if (response.data is List) {
        for (var item in (response.data as List)) {
          final model = UserMiniModel.fromJson(item);
          resultMap[model.id] = model;
        }
      }
    }
    return resultMap;
  }

  @override
  Future<PaginatedResponse<UserListModel>> list({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.users.list,
      queryParameters: queryParameters,
    );
    return PaginatedResponse.fromApi(response.data, UserListModel.fromJson);
  }

  @override
  Future<UserFullModel?> getById(String id) async {
    final response = await apiClient.get(ApiEndpoints.users.getById(id));
    if (response.success && response.data != null) {
      return UserFullModel.fromJson(response.data);
    }
    return null;
  }

  @override
  Future<ApiResponse> update(String id, Map<String, dynamic> data) async {
    return apiClient.patch(ApiEndpoints.users.update(id), data: data);
  }

  @override
  Future<ApiResponse> updatePrivacy(
    String id,
    Map<String, dynamic> data,
  ) async {
    return apiClient.patch(ApiEndpoints.users.updatePrivacy(id), data: data);
  }

  @override
  Future<ApiResponse> deleteUser(String id) async {
    return apiClient.delete(ApiEndpoints.users.deleteUser(id));
  }

  @override
  Future<ApiResponse> restore(String id) async {
    return apiClient.post(ApiEndpoints.users.restore(id));
  }

  @override
  Future<ApiResponse> block(String id, String reason) async {
    return apiClient.post(
      ApiEndpoints.users.block(id),
      data: {'reason': reason},
    );
  }

  @override
  Future<ApiResponse> unblock(String id) async {
    return apiClient.post(ApiEndpoints.users.unblock(id));
  }

  @override
  Future<ApiResponse> suspend(String id, String reason, String duration) async {
    return apiClient.post(
      ApiEndpoints.users.suspend(id),
      data: {'reason': reason, 'duration': duration},
    );
  }

  @override
  Future<ApiResponse> activate(String id) async {
    return apiClient.post(ApiEndpoints.users.activate(id));
  }

  @override
  Future<ApiResponse> changeEmail(
    String id,
    String newEmail,
    String challengeToken,
  ) async {
    return apiClient.post(
      ApiEndpoints.users.changeEmail(id),
      data: {'newEmail': newEmail, 'challengeToken': challengeToken},
    );
  }

  @override
  Future<ApiResponse> changePhone(
    String id,
    String newPhone,
    String challengeToken,
  ) async {
    return apiClient.post(
      ApiEndpoints.users.changePhone(id),
      data: {'newPhone': newPhone, 'challengeToken': challengeToken},
    );
  }

  @override
  Future<ApiResponse> changeAadhaar(
    String id,
    String newAadhaar,
    String challengeToken,
  ) async {
    return apiClient.post(
      ApiEndpoints.users.changeAadhaar(id),
      data: {'newAadhaar': newAadhaar, 'challengeToken': challengeToken},
    );
  }
}
