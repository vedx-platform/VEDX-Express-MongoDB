import 'dart:io';
import 'package:dio/dio.dart';

abstract class IFileTransferService {
  /// Upload a file or chunk directly to a pre-signed URL.
  Future<bool> uploadToSignedUrl({
    required File file,
    required String uploadUrl,
    String method = "PUT",
    Map<String, dynamic> headers = const {},
    String? mimeType,
    int? startByte,
    int? endByte,
    CancelToken? cancelToken,
    void Function(int sent, int total)? onSendProgress,
  });

  /// Upload byte stream directly from memory for multipart chunking.
  /// Returns the ETag required for multipart completion.
  Future<String> uploadChunkToSignedUrl({
    required List<int> chunkData,
    required String uploadUrl,
    String method = "PUT",
    CancelToken? cancelToken,
    void Function(int sent, int total)? onSendProgress,
  });

  /// Downloads file stream and writes to local file system.
  Future<void> downloadFileStream({
    required String downloadUrl,
    required String savePath,
    required int existingLength,
    CancelToken? cancelToken,
    void Function(int received, int total)? onReceiveProgress,
  });
}
