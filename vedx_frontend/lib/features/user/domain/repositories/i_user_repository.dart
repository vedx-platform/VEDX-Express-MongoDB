import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/features/user/data/models/user_full_model.dart';
import 'package:vedx_frontend/features/user/data/models/user_list_model.dart';
import 'package:vedx_frontend/features/user/data/models/user_mini_model.dart';

abstract class IUserRepository {
  Future<PaginatedResponse<UserMiniModel>> listMini({
    Map<String, dynamic>? queryParameters,
  });
  Future<UserMiniModel?> getMiniById(String id);
  Future<Map<String, UserMiniModel>> getMiniByIds(List<String> ids);
  Future<PaginatedResponse<UserListModel>> list({
    Map<String, dynamic>? queryParameters,
  });
  Future<UserFullModel?> getById(String id);
  Future<ApiResponse> update(String id, Map<String, dynamic> data);
  Future<ApiResponse> updatePrivacy(String id, Map<String, dynamic> data);
  Future<ApiResponse> deleteUser(String id);
  Future<ApiResponse> restore(String id);
  Future<ApiResponse> block(String id, String reason);
  Future<ApiResponse> unblock(String id);
  Future<ApiResponse> suspend(String id, String reason, String duration);
  Future<ApiResponse> activate(String id);
  Future<ApiResponse> changeEmail(
    String id,
    String newEmail,
    String challengeToken,
  );
  Future<ApiResponse> changePhone(
    String id,
    String newPhone,
    String challengeToken,
  );
  Future<ApiResponse> changeAadhaar(
    String id,
    String newAadhaar,
    String challengeToken,
  );
}
