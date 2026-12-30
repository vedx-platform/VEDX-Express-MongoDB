import 'dart:io';
import 'package:dio/dio.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_purpose.dart';
import 'package:vedx_frontend/core/files/domain/enums/upload_status.dart';
import 'package:vedx_frontend/core/files/domain/models/file_model.dart';

class UploadTask {
  final String taskId;
  final File file;
  final String fileName;
  final FilePurpose purpose;
  UploadStatus status;
  double progress;
  int uploadedBytes;
  int totalBytes;
  String? error;
  CancelToken? cancelToken;
  String? sessionId;
  String? fileId;
  FileModel? result;

  UploadTask({
    required this.taskId,
    required this.file,
    required this.fileName,
    this.purpose = FilePurpose.userDocument,
    this.status = UploadStatus.pending,
    this.progress = 0.0,
    this.uploadedBytes = 0,
    this.totalBytes = 0,
    this.error,
    this.cancelToken,
    this.sessionId,
    this.fileId,
    this.result,
  });

  /// Resets the task state for retries
  void reset() {
    status = UploadStatus.pending;
    progress = 0.0;
    uploadedBytes = 0;
    error = null;
    cancelToken = CancelToken();
  }
}
