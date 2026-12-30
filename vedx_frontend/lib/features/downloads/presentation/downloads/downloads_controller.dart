import 'package:get/get.dart';
import 'package:vedx_frontend/features/downloads/services/download_service.dart';
import 'package:vedx_frontend/features/downloads/domain/models/download_task.dart';

class DownloadsController extends GetxController {
  final rxTasks = <DownloadTask>[].obs;

  @override
  void onInit() {
    super.onInit();
    rxTasks.assignAll(DownloadService.instance.tasks);
    rxTasks.bindStream(DownloadService.instance.tasksStream);
  }

  void pauseDownload(String fileId) {
    DownloadService.instance.pauseDownload(fileId);
  }

  void resumeDownload(String fileId) {
    DownloadService.instance.resumeDownload(fileId);
  }

  void cancelDownload(String fileId) {
    DownloadService.instance.cancelDownload(fileId);
  }

  void restartDownload(String fileId) {
    DownloadService.instance.restartDownload(fileId);
  }
}
