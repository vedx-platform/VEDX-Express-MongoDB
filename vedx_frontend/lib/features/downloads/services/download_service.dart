import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:vedx_frontend/core/files/domain/repositories/i_file_api_repository.dart';
import 'package:vedx_frontend/core/files/domain/services/i_file_transfer_service.dart';
import 'package:vedx_frontend/features/downloads/domain/enums/download_status.dart';
import 'package:vedx_frontend/features/downloads/domain/models/download_task.dart';
import 'package:vedx_frontend/core/storage/hive_service.dart';

class DownloadService {
  DownloadService(this._apiRepo, this._transferService);

  static DownloadService get instance => Get.find<DownloadService>();

  final IFileApiRepository _apiRepo;
  final IFileTransferService _transferService;

  final Map<String, DownloadTask> _tasks = {};

  final _taskStreamController =
      StreamController<List<DownloadTask>>.broadcast();
  final _overallProgressController = StreamController<double>.broadcast();

  Stream<List<DownloadTask>> get tasksStream => _taskStreamController.stream;
  Stream<double> get overallProgressStream => _overallProgressController.stream;

  List<DownloadTask> get tasks => _tasks.values.toList();
  DownloadTask? getTask(String fileId) => _tasks[fileId];

  bool _initialized = false;
  Timer? _saveTimer;
  bool _isSavePending = false;

  /// Get aggregated progress across all tasks (active and completed)
  double get overallProgress {
    final list = tasks;
    if (list.isEmpty) return 0.0;
    int totalDownloaded = 0;
    int totalSize = 0;
    for (final task in list) {
      totalDownloaded += task.downloadedBytes;
      totalSize += task.totalBytes > 0 ? task.totalBytes : task.downloadedBytes;
    }
    return totalSize > 0 ? totalDownloaded / totalSize : 0.0;
  }

  /// Initialize persistent state loading task history
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      if (HiveService.contains(HiveService.cacheBox, 'downloads_task_list')) {
        final stored = HiveService.read<List<dynamic>>(
          HiveService.cacheBox,
          'downloads_task_list',
        );
        if (stored != null) {
          for (final item in stored) {
            if (item is Map) {
              final taskJson = Map<String, dynamic>.from(item);
              final task = DownloadTask.fromJson(taskJson);
              _tasks[task.fileId] = task;
            }
          }
          _notifyListeners();
        }
      }
    } catch (e) {
      debugPrint("Failed to load downloads state: $e");
    }
  }

  void _notifyListeners() {
    _taskStreamController.add(tasks);
    _overallProgressController.add(overallProgress);
    _saveTasksToHiveThrottled();
  }

  void _saveTasksToHiveThrottled() {
    if (_isSavePending) return;
    _isSavePending = true;
    _saveTimer = Timer(const Duration(milliseconds: 500), () async {
      _isSavePending = false;
      await _saveTasksToHive();
    });
  }

  Future<void> _saveTasksToHiveImmediate() async {
    _saveTimer?.cancel();
    _isSavePending = false;
    await _saveTasksToHive();
  }

  Future<void> _saveTasksToHive() async {
    try {
      final jsonList = _tasks.values.map((t) => t.toJson()).toList();
      await HiveService.write(
        HiveService.cacheBox,
        'downloads_task_list',
        jsonList,
      );
    } catch (e) {
      debugPrint("Failed to save downloads state: $e");
    }
  }

  /// Safely resolves the downloads directory across desktop platforms with fallback for mobile
  Future<Directory> _getSafeDownloadsDirectory() async {
    if (!kIsWeb) {
      if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        try {
          final dir = await getDownloadsDirectory();
          if (dir != null) return dir;
        } catch (e) {
          debugPrint("Failed to get downloads directory, falling back: $e");
        }
      }
    }
    return await getApplicationDocumentsDirectory();
  }

  /// Request access check/metadata and queue download task
  Future<void> startDownload(String fileId, {String? fileName}) async {
    if (_tasks.containsKey(fileId)) {
      final task = _tasks[fileId]!;
      if (task.status == DownloadStatus.completed) {
        if (await File(task.savePath).exists()) {
          debugPrint("File already downloaded and exists: ${task.savePath}");
          return;
        } else {
          await restartDownload(fileId);
          return;
        }
      }
      if (task.status == DownloadStatus.downloading ||
          task.status == DownloadStatus.pending) {
        debugPrint("Download already in progress for fileId: $fileId");
        return;
      }
      await resumeDownload(fileId);
      return;
    }

    try {
      final fileMetadata = await _apiRepo.getFileMetadata(fileId);
      final actualFileName =
          fileName ?? (fileMetadata.fileName.isNotEmpty ? fileMetadata.fileName : 'download_$fileId');

      final dir = await _getSafeDownloadsDirectory();
      final String savePath = p.join(dir.path, actualFileName);

      final task = DownloadTask(
        fileId: fileId,
        fileName: actualFileName,
        savePath: savePath,
        status: DownloadStatus.pending,
        cancelToken: CancelToken(),
      );

      _tasks[fileId] = task;
      _notifyListeners();
      await _saveTasksToHiveImmediate();

      _executeDownload(task);
    } catch (e) {
      debugPrint("Failed to initiate download: $e");
      rethrow;
    }
  }

  Future<void> _executeDownload(DownloadTask task) async {
    task.status = DownloadStatus.downloading;
    task.error = null;
    task.cancelToken ??= CancelToken();
    _notifyListeners();
    await _saveTasksToHiveImmediate();

    final String tempPath = "${task.savePath}.part";
    final tempFile = File(tempPath);

    int retryCount = 0;
    const int maxRetries = 3;

    while (retryCount <= maxRetries) {
      try {
        int existingLength = 0;
        if (await tempFile.exists()) {
          existingLength = await tempFile.length();
        }

        final downloadUrl = await _apiRepo.getDownloadUrl(task.fileId);

        await _transferService.downloadFileStream(
          downloadUrl: downloadUrl,
          savePath: tempPath,
          existingLength: existingLength,
          cancelToken: task.cancelToken,
          onReceiveProgress: (received, total) {
            task.totalBytes = total > 0 ? total : task.totalBytes;
            task.downloadedBytes = received;
            if (task.totalBytes > 0) {
              task.progress = received / task.totalBytes;
            }
            _notifyListeners();
          },
        );

        // Rename part file to actual save path
        final actualFile = File(task.savePath);
        if (await actualFile.exists()) {
          await actualFile.delete();
        }
        await tempFile.rename(task.savePath);

        task.status = DownloadStatus.completed;
        task.progress = 1.0;
        task.downloadedBytes = task.totalBytes > 0
            ? task.totalBytes
            : task.downloadedBytes;
        _notifyListeners();
        await _saveTasksToHiveImmediate();
        return; // Success
      } catch (e) {
        final isCancelled =
            (task.cancelToken?.isCancelled == true) ||
            (e is DioException && e.type == DioExceptionType.cancel) ||
            e.toString().contains("Cancelled by user") ||
            e.toString().contains("Paused by user");

        if (isCancelled) {
          task.status = DownloadStatus.paused;
          _notifyListeners();
          await _saveTasksToHiveImmediate();
          return;
        }

        retryCount++;
        if (retryCount <= maxRetries) {
          final delaySeconds = retryCount * 2;
          task.error = "Connection lost. Retrying in ${delaySeconds}s...";
          _notifyListeners();

          await Future.delayed(Duration(seconds: delaySeconds));

          if (task.cancelToken?.isCancelled == true) {
            task.status = DownloadStatus.paused;
            _notifyListeners();
            await _saveTasksToHiveImmediate();
            return;
          }
        } else {
          task.status = DownloadStatus.failed;
          task.error = e.toString();
          _notifyListeners();
          await _saveTasksToHiveImmediate();
          return;
        }
      }
    }
  }

  Future<void> pauseDownload(String fileId) async {
    final task = _tasks[fileId];
    if (task != null &&
        (task.status == DownloadStatus.downloading ||
            task.status == DownloadStatus.pending)) {
      task.cancelToken?.cancel("Paused by user");
      task.status = DownloadStatus.paused;
      _notifyListeners();
      await _saveTasksToHiveImmediate();
    }
  }

  Future<void> resumeDownload(String fileId) async {
    final task = _tasks[fileId];
    if (task != null &&
        (task.status == DownloadStatus.paused ||
            task.status == DownloadStatus.failed ||
            task.status == DownloadStatus.cancelled)) {
      task.cancelToken = CancelToken();
      task.status = DownloadStatus.downloading;
      _notifyListeners();
      await _saveTasksToHiveImmediate();
      _executeDownload(task);
    }
  }

  Future<void> cancelDownload(String fileId) async {
    final task = _tasks[fileId];
    if (task != null) {
      task.cancelToken?.cancel("Cancelled by user");
      task.status = DownloadStatus.cancelled;
      _notifyListeners();

      final tempFile = File("${task.savePath}.part");
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }

      _tasks.remove(fileId);
      _notifyListeners();
      await _saveTasksToHiveImmediate();
    }
  }

  Future<void> retryDownload(String fileId) async {
    await resumeDownload(fileId);
  }

  Future<void> restartDownload(String fileId) async {
    final task = _tasks[fileId];
    if (task != null) {
      task.cancelToken?.cancel("Restarting download");

      final tempFile = File("${task.savePath}.part");
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }

      final actualFile = File(task.savePath);
      if (await actualFile.exists()) {
        try {
          await actualFile.delete();
        } catch (_) {}
      }

      task.progress = 0.0;
      task.downloadedBytes = 0;
      task.totalBytes = 0;
      task.error = null;
      task.cancelToken = CancelToken();
      task.status = DownloadStatus.downloading;

      _notifyListeners();
      await _saveTasksToHiveImmediate();

      _executeDownload(task);
    }
  }
}
