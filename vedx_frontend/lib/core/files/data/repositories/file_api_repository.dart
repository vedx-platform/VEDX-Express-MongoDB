import 'package:vedx_frontend/core/api/api_endpoints.dart';
import 'package:vedx_frontend/core/api/network_exception.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_purpose.dart';
import 'package:vedx_frontend/core/files/domain/enums/owner_type.dart';
import 'package:vedx_frontend/core/files/domain/models/file_model.dart';
import 'package:vedx_frontend/core/files/domain/models/upload_intent.dart';
import 'package:vedx_frontend/core/files/domain/repositories/i_file_api_repository.dart';
import 'package:vedx_frontend/core/repositories/base_repository.dart';

class FileApiRepository extends BaseRepository implements IFileApiRepository {
  FileApiRepository._() : super();
  static final instance = FileApiRepository._();

  // ========== Modern Upload Sessions ==========

  @override
  Future<UploadIntent> createUploadSession({
    required FilePurpose purpose,
    required String originalName,
    required String declaredMimeType,
    required int sizeBytes,
  }) async {
    final res = await apiClient.post(
      ApiEndpoints.files.uploadSessions,
      data: {
        'purpose': purpose.value,
        'originalName': originalName,
        'declaredMimeType': declaredMimeType,
        'sizeBytes': sizeBytes,
      },
    );
    if (!res.success) throw UnknownNetworkException(message: res.message);
    return UploadIntent.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  @override
  Future<List<UploadIntent>> createBulkUploadSessions(
    List<({FilePurpose purpose, String originalName, String declaredMimeType, int sizeBytes})> items,
  ) async {
    final res = await apiClient.post(
      ApiEndpoints.files.uploadSessionsBulk,
      data: {
        'items': items
            .map(
              (item) => {
                'purpose': item.purpose.value,
                'originalName': item.originalName,
                'declaredMimeType': item.declaredMimeType,
                'sizeBytes': item.sizeBytes,
              },
            )
            .toList(),
      },
    );
    if (!res.success) throw UnknownNetworkException(message: res.message);
    final list = res.data as List;
    return list
        .map((e) => UploadIntent.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<String> getUploadPartUrl(String sessionId, int partNumber) async {
    final res = await apiClient.post(
      ApiEndpoints.files.uploadPart(sessionId, partNumber),
    );
    if (!res.success) throw UnknownNetworkException(message: res.message);
    final data = Map<String, dynamic>.from(res.data as Map);
    return data['url'] as String;
  }

  @override
  Future<FileModel> completeUploadSession(
    String sessionId, {
    List<Map<String, dynamic>>? parts,
  }) async {
    final res = await apiClient.post(
      ApiEndpoints.files.completeUploadSession(sessionId),
      data: parts != null ? {'parts': parts} : null,
    );
    if (!res.success) throw UnknownNetworkException(message: res.message);
    return FileModel.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  @override
  Future<List<FileModel>> completeBulkUploadSessions(List<String> sessionIds) async {
    final res = await apiClient.post(
      ApiEndpoints.files.completeUploadSessionsBulk,
      data: {'sessionIds': sessionIds},
    );
    if (!res.success) throw UnknownNetworkException(message: res.message);
    final list = res.data as List;
    return list
        .map((e) => FileModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> abortUploadSession(String sessionId) async {
    final res = await apiClient.post(
      ApiEndpoints.files.abortUploadSession(sessionId),
    );
    if (!res.success) throw UnknownNetworkException(message: res.message);
  }

  // ========== URLs & Metadata ==========

  @override
  Future<String> getFileUrl(String fileId) async {
    return getDownloadUrl(fileId);
  }

  @override
  Future<String> getDownloadUrl(String fileId, {String variant = 'original'}) async {
    final res = await apiClient.get(
      ApiEndpoints.files.download(fileId),
      queryParameters: {'variant': variant},
    );
    if (!res.success) throw UnknownNetworkException(message: res.message);
    return (res.data as Map)['url'] as String;
  }

  @override
  Future<String> getPreviewUrl(String fileId, {String variant = 'thumb_300'}) async {
    final res = await apiClient.get(
      ApiEndpoints.files.preview(fileId),
      queryParameters: {'variant': variant},
    );
    if (!res.success) throw UnknownNetworkException(message: res.message);
    return (res.data as Map)['url'] as String;
  }

  @override
  Future<FileModel> getFileMetadata(String fileId) async {
    final res = await apiClient.get(ApiEndpoints.files.metadata(fileId));
    if (!res.success) throw UnknownNetworkException(message: res.message);
    return FileModel.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  @override
  Future<Map<String, dynamic>> getFilesByOwner({
    required OwnerType ownerType,
    required String ownerId,
    String? module,
    String? purpose,
    String? status,
    bool? isCurrent,
    int limit = 50,
    String? cursor,
  }) async {
    final res = await apiClient.get(
      ApiEndpoints.files.owner(ownerType.value, ownerId),
      queryParameters: {
        'module': module,
        'purpose': purpose,
        'status': status,
        'isCurrent': isCurrent,
        'limit': limit,
        'cursor': cursor,
      }..removeWhere((key, value) => value == null),
    );
    if (!res.success) throw UnknownNetworkException(message: res.message);
    return res.data as Map<String, dynamic>;
  }

  // ========== Deletion & Stats ==========

  @override
  Future<void> deleteFile(String fileId) async {
    final res = await apiClient.delete(ApiEndpoints.files.delete(fileId));
    if (!res.success) throw UnknownNetworkException(message: res.message);
  }

  @override
  Future<List<dynamic>> deleteBulkFiles(List<String> fileIds) async {
    final res = await apiClient.delete(
      ApiEndpoints.files.deleteBulk,
      data: {'fileIds': fileIds},
    );
    if (!res.success) throw UnknownNetworkException(message: res.message);
    return res.data as List<dynamic>;
  }

  @override
  Future<List<dynamic>> getFileStats() async {
    final res = await apiClient.get(ApiEndpoints.files.stats);
    if (!res.success) throw UnknownNetworkException(message: res.message);
    return res.data is List ? res.data as List<dynamic> : [res.data];
  }
}
