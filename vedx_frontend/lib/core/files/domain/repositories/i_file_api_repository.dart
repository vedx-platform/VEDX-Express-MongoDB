import 'package:vedx_frontend/core/files/domain/enums/file_purpose.dart';
import 'package:vedx_frontend/core/files/domain/enums/owner_type.dart';
import 'package:vedx_frontend/core/files/domain/models/file_model.dart';
import 'package:vedx_frontend/core/files/domain/models/upload_intent.dart';

abstract class IFileApiRepository {
  /// Create a single upload session on the backend
  Future<UploadIntent> createUploadSession({
    required FilePurpose purpose,
    required String originalName,
    required String declaredMimeType,
    required int sizeBytes,
  });

  /// Create bulk upload sessions on the backend
  Future<List<UploadIntent>> createBulkUploadSessions(
    List<({FilePurpose purpose, String originalName, String declaredMimeType, int sizeBytes})> items,
  );

  /// Finalize an upload session once bytes have landed in storage (with optional multipart parts)
  Future<FileModel> completeUploadSession(
    String sessionId, {
    List<Map<String, dynamic>>? parts,
  });

  /// Get pre-signed upload URL for an individual S3 multipart chunk
  Future<String> getUploadPartUrl(String sessionId, int partNumber);

  /// Finalize multiple upload sessions
  Future<List<FileModel>> completeBulkUploadSessions(List<String> sessionIds);

  /// Abort an in-flight upload session and release quota
  Future<void> abortUploadSession(String sessionId);

  /// Get pre-signed URL for downloading a file
  Future<String> getDownloadUrl(String fileId, {String variant = 'original'});

  /// Get pre-signed URL for previewing a file
  Future<String> getPreviewUrl(String fileId, {String variant = 'thumb_300'});

  /// Access metadata & URLs
  Future<String> getFileUrl(String fileId);
  Future<FileModel> getFileMetadata(String fileId);

  /// Delete files
  Future<void> deleteFile(String fileId);
  Future<List<dynamic>> deleteBulkFiles(List<String> fileIds);
  Future<List<dynamic>> getFileStats();

  Future<Map<String, dynamic>> getFilesByOwner({
    required OwnerType ownerType,
    required String ownerId,
    String? module,
    String? purpose,
    String? status,
    bool? isCurrent,
    int limit = 50,
    String? cursor,
  });
}
