import 'dart:io';
import 'package:dio/dio.dart';
import 'package:vedx_frontend/core/files/domain/services/i_file_transfer_service.dart';
import 'package:vedx_frontend/core/api/network_exception.dart';

class StorageTransferService implements IFileTransferService {
  StorageTransferService._();
  static final instance = StorageTransferService._();

  /// Direct Dio client that bypasses all standard VEDX interceptors.
  /// It connects directly to S3/GCS without adding Auth tokens or caching.
  final Dio _directDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(minutes: 10),
    ),
  );

  @override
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
  }) async {
    final int size = await file.length();

    // Support range uploads if specified
    final bool isPartial = startByte != null && endByte != null;
    final int contentLength = isPartial ? (endByte - startByte + 1) : size;

    Stream<List<int>> dataStream;
    if (isPartial) {
      dataStream = file.openRead(startByte, endByte + 1);
    } else {
      dataStream = file.openRead();
    }

    final Response uploadResponse = await _directDio.request(
      uploadUrl,
      data: dataStream,
      onSendProgress: onSendProgress,
      cancelToken: cancelToken,
      options: Options(
        method: method,
        headers: {
          'Content-Length': contentLength.toString(),
          if (mimeType != null && mimeType.isNotEmpty) 'Content-Type': mimeType,
          for (final entry in headers.entries) entry.key: entry.value.toString(),
        },
      ),
    );

    return uploadResponse.statusCode == 200 || uploadResponse.statusCode == 201;
  }

  @override
  Future<String> uploadChunkToSignedUrl({
    required List<int> chunkData,
    required String uploadUrl,
    String method = "PUT",
    CancelToken? cancelToken,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final uploadResponse = await _directDio.request(
      uploadUrl,
      data: Stream.fromIterable([chunkData]),
      onSendProgress: onSendProgress,
      cancelToken: cancelToken,
      options: Options(
        method: method,
        headers: {"Content-Length": chunkData.length.toString()},
      ),
    );

    if (uploadResponse.statusCode != 200 && uploadResponse.statusCode != 201) {
      throw UnknownNetworkException(
        message: "Failed to upload part. Status: ${uploadResponse.statusCode}",
      );
    }

    final etagHeader =
        uploadResponse.headers.value('etag') ??
        uploadResponse.headers.value('ETag');
    if (etagHeader == null) {
      throw UnknownNetworkException(
        message: "No ETag header returned from storage provider for part",
      );
    }

    // Clean quotes from ETag
    return etagHeader.replaceAll('"', '');
  }

  @override
  Future<void> downloadFileStream({
    required String downloadUrl,
    required String savePath,
    required int existingLength,
    CancelToken? cancelToken,
    void Function(int received, int total)? onReceiveProgress,
  }) async {
    final tempFile = File(savePath);
    final parentDir = tempFile.parent;
    if (!await parentDir.exists()) {
      await parentDir.create(recursive: true);
    }

    IOSink? sink;
    try {
      final response = await _directDio.get<ResponseBody>(
        downloadUrl,
        options: Options(
          responseType: ResponseType.stream,
          headers: existingLength > 0
              ? {'Range': 'bytes=$existingLength-'}
              : null,
        ),
        cancelToken: cancelToken,
      );

      final statusCode = response.statusCode ?? 200;
      final bool isResume = statusCode == 206;

      if (!isResume) {
        existingLength = 0;
        sink = tempFile.openWrite(mode: FileMode.write);
      } else {
        sink = tempFile.openWrite(mode: FileMode.append);
      }

      final contentLengthHeader =
          response.data?.headers['content-length'] ??
          response.data?.headers['Content-Length'];
      final int totalBytes =
          (contentLengthHeader != null && contentLengthHeader.isNotEmpty)
          ? int.parse(contentLengthHeader.first) + existingLength
          : -1;

      int downloaded = existingLength;

      await for (final chunk in response.data!.stream) {
        if (cancelToken?.isCancelled == true) {
          throw DioException(
            requestOptions: RequestOptions(path: downloadUrl),
            type: DioExceptionType.cancel,
            message: "Cancelled by user",
          );
        }
        sink.add(chunk);
        downloaded += chunk.length;
        onReceiveProgress?.call(downloaded, totalBytes);
      }

      await sink.close();
      sink = null;

      if (totalBytes > 0 && downloaded < totalBytes) {
        throw DioException(
          requestOptions: RequestOptions(path: downloadUrl),
          type: DioExceptionType.receiveTimeout,
          message: "Stream connection closed prematurely",
        );
      }
    } catch (e) {
      if (sink != null) {
        try {
          await sink.close();
        } catch (_) {}
      }
      rethrow;
    }
  }
}
