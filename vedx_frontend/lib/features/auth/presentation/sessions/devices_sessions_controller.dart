import 'package:get/get.dart';
import 'package:vedx_frontend/features/auth/data/models/session_model.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

class DevicesSessionsController extends GetxController {
  final IAuthRepository _repository;

  DevicesSessionsController(this._repository);

  final RxList<SessionModel> sessions = <SessionModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString revokingId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSessions();
  }

  Future<void> fetchSessions() async {
    try {
      isLoading.value = true;

      final res = await _repository.getActiveSessions();

      if (!res.success) {
        AppSnackBar.showError(res.message);
        return;
      }

      final list = res.data['sessions'] as List? ?? [];
      sessions.value = list.map((e) => SessionModel.fromSessionDTO(e)).toList();
    } catch (e) {
      AppSnackBar.showError('Failed to load sessions');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> revokeSession(String sessionId) async {
    try {
      revokingId.value = sessionId;

      final res = await _repository.revokeSession(sessionId);

      if (!res.success) {
        AppSnackBar.showError(res.message);
        return;
      }

      sessions.removeWhere((s) => s.id == sessionId);
      AppSnackBar.showSuccess('Session revoked');
    } catch (e) {
      AppSnackBar.showError('Failed to revoke session');
    } finally {
      revokingId.value = '';
    }
  }
}
