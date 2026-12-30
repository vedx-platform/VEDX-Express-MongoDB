import 'package:vedx_frontend/core/api/api_client.dart';
import 'package:vedx_frontend/core/api/network_exception.dart';

/// Base Repository class providing common API client access and execution wrappers.
abstract class BaseRepository {
  final ApiClient apiClient;

  BaseRepository({ApiClient? client})
    : apiClient = client ?? ApiClient.instance;

  /// Executes an async repository action and ensures all errors are mapped to [NetworkException].
  Future<T> safeCall<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownNetworkException(message: e.toString());
    }
  }
}
