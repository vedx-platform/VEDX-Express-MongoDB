import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_purpose.dart';
import 'package:vedx_frontend/core/files/domain/enums/upload_status.dart';
import 'package:vedx_frontend/core/files/domain/models/upload_task.dart';
import 'package:vedx_frontend/core/files/domain/repositories/i_file_api_repository.dart';
import 'package:vedx_frontend/core/files/domain/services/i_file_transfer_service.dart';
import 'package:vedx_frontend/shared/utils/file_utils.dart';

class UploadService {
  UploadService(this._apiRepo, this._transferService);

  static UploadService get instance => Get.find<UploadService>();

  final IFileApiRepository _apiRepo;
  final IFileTransferService _transferService;

  static const int _maxConcurrentUploads = 2;
  int _activeUploadCount = 0;

  final Map<String, UploadTask> _tasks = {};
  final List<String> _queuedTaskIds = [];

  final _taskStreamController = StreamController<List<UploadTask>>.broadcast();
  Stream<List<UploadTask>> get tasksStream => _taskStreamController.stream;

  List<UploadTask> get tasks => _tasks.values.toList();
  UploadTask? getTask(String taskId) => _tasks[taskId];

  bool get isBusy => _activeUploadCount > 0 || _queuedTaskIds.isNotEmpty;

  void _notifyListeners() {
    if (!_taskStreamController.isClosed) {
      _taskStreamController.add(tasks);
    }
  }

  /// Start an upload session for a file.
  String startUpload({
    required File file,
    FilePurpose purpose = FilePurpose.userDocument,
    String? fileName,
    Map<String, dynamic>? metadata,
    String? replaceOldFileId,
  }) {
    final String resolvedFileName =
        fileName ?? file.path.split(Platform.pathSeparator).last;
    final String taskId = DateTime.now().microsecondsSinceEpoch.toString();

    final task = UploadTask(
      taskId: taskId,
      file: file,
      fileName: resolvedFileName,
      purpose: purpose,
      status: UploadStatus.pending,
      cancelToken: CancelToken(),
    );

    _tasks[taskId] = task;
    _queuedTaskIds.add(taskId);
    _notifyListeners();

    _processQueue();
    return taskId;
  }

  void _processQueue() {
    if (_activeUploadCount >= _maxConcurrentUploads || _queuedTaskIds.isEmpty) {
      return;
    }

    final nextTaskId = _queuedTaskIds.removeAt(0);
    final task = _tasks[nextTaskId];
    if (task == null || task.status == UploadStatus.cancelled) {
      _processQueue();
      return;
    }

    _activeUploadCount++;
    _executeUpload(task).whenComplete(() {
      _activeUploadCount--;
      _processQueue();
    });
  }

  Future<void> _executeUpload(UploadTask task) async {
    int attempts = 0;
    const int maxAttempts = 3;

    try {
      final int size = await task.file.length();
      task.totalBytes = size;
      task.status = UploadStatus.uploading;
      task.error = null;
      _notifyListeners();

      final String mimeType = await FileUtils.getMimeType(task.file);

      // Phase 1: Initiate session on backend (quota reservation + signed S3 URL)
      final session = await _apiRepo.createUploadSession(
        purpose: task.purpose,
        originalName: task.fileName,
        declaredMimeType: mimeType,
        sizeBytes: size,
      );

      task.sessionId = session.sessionId;
      task.fileId = session.fileId;
      _notifyListeners();

      // Phase 2: Direct binary transfer to S3 with retry mechanism
      bool uploadSuccess = false;
      List<Map<String, dynamic>>? completedParts;

      if (session.uploadType == 'MULTIPART') {
        // S3 Multipart Upload chunking loop (> 50MB)
        // Standard part size: 10MB chunks (S3 requires min 5MB per part, except the last)
        const int partSize = 10 * 1024 * 1024;
        final int totalParts = (size / partSize).ceil();
        final List<Map<String, dynamic>> partsList = [];
        final RandomAccessFile raf = await task.file.open(mode: FileMode.read);

        try {
          for (int partNumber = 1; partNumber <= totalParts; partNumber++) {
            if (task.cancelToken?.isCancelled == true) {
              throw DioException(
                requestOptions: RequestOptions(path: session.uploadUrl),
                type: DioExceptionType.cancel,
                message: 'Upload cancelled by user',
              );
            }

            final int start = (partNumber - 1) * partSize;
            final int end = min(start + partSize, size);
            final int chunkSize = end - start;
            await raf.setPosition(start);
            final List<int> chunkData = await raf.read(chunkSize);

            // Fetch signed upload URL for this specific part
            final String partUrl = await _apiRepo.getUploadPartUrl(
              session.sessionId,
              partNumber,
            );

            // Upload chunk and retrieve ETag
            final String etag = await _transferService.uploadChunkToSignedUrl(
              chunkData: chunkData,
              uploadUrl: partUrl,
              cancelToken: task.cancelToken,
              onSendProgress: (sent, _) {
                final currentTotalSent = start + sent;
                task.uploadedBytes = currentTotalSent;
                task.progress = (currentTotalSent / size).clamp(0.0, 1.0);
                _notifyListeners();
              },
            );

            partsList.add({'partNumber': partNumber, 'etag': etag});
          }
          completedParts = partsList;
          uploadSuccess = true;
        } finally {
          await raf.close();
        }
      } else {
        while (attempts < maxAttempts && !uploadSuccess) {
          attempts++;
          try {
            uploadSuccess = await _transferService.uploadToSignedUrl(
              file: task.file,
              uploadUrl: session.uploadUrl,
              method: session.method,
              headers: session.headers,
              mimeType: mimeType,
              cancelToken: task.cancelToken,
              onSendProgress: (sent, total) {
                task.uploadedBytes = sent;
                task.progress = total > 0 ? (sent / total).clamp(0.0, 1.0) : 0.0;
                _notifyListeners();
              },
            );
          } catch (transferErr) {
            if (task.cancelToken?.isCancelled == true) {
              rethrow;
            }
            if (attempts >= maxAttempts) {
              rethrow;
            }
            // Exponential backoff before retry (1s, 2s)
            await Future.delayed(Duration(milliseconds: pow(2, attempts - 1).toInt() * 1000));
          }
        }
      }

      if (!uploadSuccess) {
        throw Exception('Storage provider upload failed after $attempts attempt(s)');
      }

      // Phase 3: Finalize session on backend (BullMQ async verification & quota commit)
      final completedFile = await _apiRepo.completeUploadSession(
        session.sessionId,
        parts: completedParts,
      );

      task.status = UploadStatus.completed;
      task.progress = 1.0;
      task.uploadedBytes = size;
      task.result = completedFile;
      _notifyListeners();
    } catch (e) {
      final isCancelled =
          (task.cancelToken?.isCancelled == true) ||
          (e is DioException && e.type == DioExceptionType.cancel) ||
          e.toString().contains('Cancelled by user');

      if (isCancelled) {
        task.status = UploadStatus.cancelled;
        task.error = 'Upload cancelled by user';
        // Abort session on backend to release reserved quota bytes
        if (task.sessionId != null) {
          _apiRepo.abortUploadSession(task.sessionId!).catchError((_) {});
        }
      } else {
        task.status = UploadStatus.failed;
        task.error = e is DioException ? e.message ?? e.toString() : e.toString();
        // Abort failed session on backend
        if (task.sessionId != null) {
          _apiRepo.abortUploadSession(task.sessionId!).catchError((_) {});
        }
      }
      _notifyListeners();
    }
  }

  /// Retry an individual failed task.
  void retryUpload(String taskId) {
    final task = _tasks[taskId];
    if (task != null && task.status == UploadStatus.failed) {
      task.reset();
      _queuedTaskIds.add(taskId);
      _notifyListeners();
      _processQueue();
    }
  }

  /// Cancel or remove task from tracking.
  void removeTask(String taskId) {
    final task = _tasks.remove(taskId);
    _queuedTaskIds.remove(taskId);

    if (task != null) {
      if (task.status == UploadStatus.uploading || task.status == UploadStatus.pending) {
        task.cancelToken?.cancel('Cancelled by user');
        if (task.sessionId != null) {
          _apiRepo.abortUploadSession(task.sessionId!).catchError((_) {});
        }
      }
      _notifyListeners();
    }
  }

  void cancelUpload(String taskId) => removeTask(taskId);

  void pauseUpload(String taskId) {
    removeTask(taskId);
  }

  Future<void> resumeUpload(String taskId) async {
    retryUpload(taskId);
  }
}
