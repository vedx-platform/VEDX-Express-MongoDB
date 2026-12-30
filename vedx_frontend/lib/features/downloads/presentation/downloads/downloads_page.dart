import 'package:vedx_frontend/features/downloads/domain/enums/download_status.dart';
import 'package:vedx_frontend/features/downloads/domain/models/download_task.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/features/downloads/presentation/downloads/downloads_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';

class DownloadsPage extends GetView<DownloadsController> {
  const DownloadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: "Downloads"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Obx(() {
          final list = controller.rxTasks;

          if (list.isEmpty) {
            return _buildEmptyState(context);
          }

          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _buildTaskCard(context, list[index]);
            },
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return const AppStateView(
      type: AppStateViewType.noData,
      title: "No active downloads",
      subtitle: "Downloaded file attachments will appear here.",
    );
  }

  Widget _buildTaskCard(BuildContext context, DownloadTask task) {
    final isDownloading = task.status == DownloadStatus.downloading;
    final isPaused = task.status == DownloadStatus.paused;
    final isFailed = task.status == DownloadStatus.failed;
    final isCompleted = task.status == DownloadStatus.completed;

    // Helper to format bytes
    String formatBytes(int bytes) {
      if (bytes <= 0) return "0.0 B";
      final num = bytes / (1024 * 1024);
      return "${num.toStringAsFixed(2)} MB";
    }

    String getStatusText() {
      switch (task.status) {
        case DownloadStatus.pending:
          return "Pending...";
        case DownloadStatus.downloading:
          return "${(task.progress * 100).toInt()}% - Downloading...";
        case DownloadStatus.paused:
          return "Paused";
        case DownloadStatus.completed:
          return "Saved successfully";
        case DownloadStatus.failed:
          return "Failed";
        case DownloadStatus.cancelled:
          return "Cancelled";
      }
    }

    IconData getFileIcon() {
      final ext = p.extension(task.fileName).replaceAll('.', '').toLowerCase();
      if (ext == 'pdf') return Icons.picture_as_pdf;
      if (ext == 'jpg' || ext == 'jpeg' || ext == 'png' || ext == 'webp') {
        return Icons.image;
      }
      if (ext == 'mp4' || ext == 'mov' || ext == 'avi') return Icons.movie;
      if (ext == 'mp3' || ext == 'wav') return Icons.audiotrack;
      if (ext == 'zip' || ext == 'rar') return Icons.archive;
      return Icons.insert_drive_file;
    }

    Color getFileIconColor(BuildContext context) {
      final ext = p.extension(task.fileName).replaceAll('.', '').toLowerCase();
      if (ext == 'pdf') return Colors.red.shade600;
      if (ext == 'jpg' || ext == 'jpeg' || ext == 'png' || ext == 'webp') {
        return Colors.blue.shade600;
      }
      if (ext == 'mp4' || ext == 'mov' || ext == 'avi') {
        return Colors.purple.shade600;
      }
      if (ext == 'zip' || ext == 'rar') return Colors.orange.shade600;
      return AppColors.primary(context);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Icon Box
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: getFileIconColor(context).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  getFileIcon(),
                  color: getFileIconColor(context),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),

              // Name and state details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isCompleted
                          ? "Size: ${formatBytes(task.totalBytes)}"
                          : "${formatBytes(task.downloadedBytes)} / ${formatBytes(task.totalBytes)}",
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.onSurfaceVariant(context),
                      ),
                    ),
                  ],
                ),
              ),

              // Controls
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isDownloading)
                    IconButton(
                      icon: const Icon(Icons.pause, color: Colors.blue),
                      onPressed: () => controller.pauseDownload(task.fileId),
                    )
                  else if (isPaused || isFailed)
                    IconButton(
                      icon: const Icon(Icons.play_arrow, color: Colors.green),
                      onPressed: () => controller.resumeDownload(task.fileId),
                    ),

                  if (!isCompleted)
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => controller.cancelDownload(task.fileId),
                    )
                  else ...[
                    IconButton(
                      icon: const Icon(
                        Icons.replay_rounded,
                        color: Colors.blue,
                      ),
                      onPressed: () => controller.restartDownload(task.fileId),
                      tooltip: "Restart Download",
                    ),
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 24,
                    ),
                  ],
                ],
              ),
            ],
          ),

          if (!isCompleted) ...[
            const SizedBox(height: 8),
            // Progress Bar
            LinearProgressIndicator(
              value: task.progress,
              backgroundColor: Colors.grey.shade200,
              color: isFailed ? Colors.red : AppColors.primary(context),
              minHeight: 4,
            ),
          ],

          const SizedBox(height: 6),
          // Status Text
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                getStatusText(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: isFailed
                      ? Colors.red
                      : isCompleted
                      ? Colors.green
                      : AppColors.onSurfaceVariant(context),
                ),
              ),
              if (task.error != null && isFailed)
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: Text(
                      task.error!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
