import 'package:dio/dio.dart';
import 'package:vedx_frontend/features/downloads/domain/enums/download_status.dart';

class DownloadTask {
  final String fileId;
  final String fileName;
  final String savePath;
  DownloadStatus status;
  double progress;
  int downloadedBytes;
  int totalBytes;
  String? error;
  CancelToken? cancelToken;

  DownloadTask({
    required this.fileId,
    required this.fileName,
    required this.savePath,
    this.status = DownloadStatus.pending,
    this.progress = 0.0,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.error,
    this.cancelToken,
  });

  Map<String, dynamic> toJson() => {
    'fileId': fileId,
    'fileName': fileName,
    'savePath': savePath,
    'status': status.name,
    'progress': progress,
    'downloadedBytes': downloadedBytes,
    'totalBytes': totalBytes,
    'error': error,
  };

  factory DownloadTask.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status'] as String;
    final status = DownloadStatus.values.firstWhere(
      (e) => e.name == statusStr,
      orElse: () => DownloadStatus.paused,
    );

    // Any task loaded from persistent storage that was left in an active state
    // (downloading or pending) is restored as paused to survive app restarts.
    final initialStatus =
        (status == DownloadStatus.downloading ||
            status == DownloadStatus.pending)
        ? DownloadStatus.paused
        : status;

    return DownloadTask(
      fileId: json['fileId'] as String,
      fileName: json['fileName'] as String,
      savePath: json['savePath'] as String,
      status: initialStatus,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      downloadedBytes: (json['downloadedBytes'] as num?)?.toInt() ?? 0,
      totalBytes: (json['totalBytes'] as num?)?.toInt() ?? 0,
      error: json['error'] as String?,
    );
  }
}
