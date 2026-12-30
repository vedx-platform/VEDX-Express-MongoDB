import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_extension.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_purpose.dart';
import 'package:vedx_frontend/core/files/domain/enums/upload_status.dart';
import 'package:vedx_frontend/core/files/domain/models/file_model.dart';
import 'package:vedx_frontend/core/files/domain/models/upload_task.dart';
import 'package:vedx_frontend/core/files/domain/policies/file_purpose_config.dart';
import 'package:vedx_frontend/core/files/services/upload_service.dart';
import 'package:vedx_frontend/features/downloads/services/download_service.dart';
import 'package:vedx_frontend/shared/components/input_field.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class AppFilePicker extends StatefulWidget {
  final FilePurpose purpose;
  final dynamic value;
  final ValueChanged<dynamic> onChanged;
  final List<FileExtension>? allowedExtensions;
  final FormFieldSetter<dynamic>? onSaved;
  final FormFieldValidator<dynamic>? validator;
  final AutovalidateMode autovalidateMode;
  final bool? allowMultiple;
  final int? maxSizeMB;
  final String label;
  final bool isRequired;
  final bool enabled;
  final FocusNode? focusNode;

  const AppFilePicker({
    super.key,
    required this.purpose,
    this.value,
    required this.onChanged,
    this.allowedExtensions,
    this.onSaved,
    this.validator,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.allowMultiple,
    this.maxSizeMB,
    this.label = 'Files',
    this.isRequired = false,
    this.enabled = true,
    this.focusNode,
  });

  @override
  State<AppFilePicker> createState() => _AppFilePickerStateWrapper();
}

class _AppFilePickerStateWrapper extends State<AppFilePicker> {
  final GlobalKey<FormFieldState<dynamic>> _formFieldKey =
      GlobalKey<FormFieldState<dynamic>>();
  final GlobalKey<_AppFilePickerWidgetState> _pickerKey =
      GlobalKey<_AppFilePickerWidgetState>();

  @override
  void didUpdateWidget(covariant AppFilePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _formFieldKey.currentState?.didChange(widget.value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = FilePurposeConfig.of(widget.purpose);
    final isMulti = widget.allowMultiple ?? (config.maxBulkFiles > 1);

    return FormField<dynamic>(
      key: _formFieldKey,
      initialValue: widget.value,
      onSaved: widget.onSaved,
      validator: (val) {
        if (_pickerKey.currentState?.hasActiveUploads == true) {
          return 'Please wait for file uploads to complete';
        }
        if (widget.validator != null) {
          return widget.validator!(val);
        }
        if (widget.isRequired) {
          if (val == null || (val is List && val.isEmpty)) {
            return '${widget.label} is required';
          }
        }
        return null;
      },
      autovalidateMode: widget.autovalidateMode,
      builder: (FormFieldState<dynamic> state) {
        return _AppFilePickerWidget(
          key: _pickerKey,
          purpose: widget.purpose,
          value: state.value,
          onChanged: (v) {
            state.didChange(v);
            widget.onChanged(v);
          },
          allowedExtensions: widget.allowedExtensions,
          allowMultiple: isMulti,
          maxSizeMB: widget.maxSizeMB ?? config.maxSizeMB,
          label: widget.label,
          isRequired: widget.isRequired,
          errorText: state.errorText,
          enabled: widget.enabled,
          focusNode: widget.focusNode,
        );
      },
    );
  }
}

class _AppFilePickerWidget extends StatefulWidget {
  const _AppFilePickerWidget({
    super.key,
    required this.purpose,
    required this.value,
    required this.onChanged,
    this.allowedExtensions,
    this.allowMultiple = false,
    required this.maxSizeMB,
    this.label = 'Files',
    this.isRequired = false,
    this.errorText,
    this.enabled = true,
    this.focusNode,
  });

  final FilePurpose purpose;
  final dynamic value;
  final ValueChanged<dynamic> onChanged;
  final bool allowMultiple;
  final int maxSizeMB;
  final String label;
  final bool isRequired;
  final String? errorText;
  final List<FileExtension>? allowedExtensions;
  final bool enabled;
  final FocusNode? focusNode;

  @override
  State<_AppFilePickerWidget> createState() => _AppFilePickerWidgetState();
}

class _AppFilePickerWidgetState extends State<_AppFilePickerWidget> {
  final List<FileModel> _uploadedFiles = [];
  final Map<String, UploadTask> _activeUploads = {};
  StreamSubscription<List<UploadTask>>? _uploadSub;

  bool get hasActiveUploads => _activeUploads.values.any(
        (t) =>
            t.status == UploadStatus.uploading ||
            t.status == UploadStatus.pending,
      );

  @override
  void initState() {
    super.initState();
    _loadInitialValues();
    _uploadSub = UploadService.instance.tasksStream.listen(_onUploadsUpdated);
  }

  @override
  void didUpdateWidget(covariant _AppFilePickerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _loadInitialValues();
    }
  }

  @override
  void dispose() {
    _uploadSub?.cancel();
    super.dispose();
  }

  void _loadInitialValues() {
    _uploadedFiles.clear();
    _uploadedFiles.addAll(FileModel.listFrom(widget.value));
  }

  void _onUploadsUpdated(List<UploadTask> tasks) {
    bool changed = false;
    final taskIds = _activeUploads.keys.toList();

    for (final taskId in taskIds) {
      final task = UploadService.instance.getTask(taskId);
      if (task == null) {
        _activeUploads.remove(taskId);
        changed = true;
        continue;
      }

      _activeUploads[taskId] = task;

      if (task.status == UploadStatus.completed && task.result != null) {
        if (!widget.allowMultiple) {
          _uploadedFiles.clear();
        }
        _uploadedFiles.add(task.result!);
        _activeUploads.remove(taskId);
        changed = true;
      } else if (task.status == UploadStatus.cancelled) {
        _activeUploads.remove(taskId);
        changed = true;
      }
    }

    if (changed) {
      _notifyChanged();
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _notifyChanged() {
    if (widget.allowMultiple) {
      widget.onChanged(_uploadedFiles);
    } else {
      widget.onChanged(_uploadedFiles.isNotEmpty ? _uploadedFiles.first : null);
    }
  }

  List<String> get _allowedExtensions {
    if (widget.allowedExtensions != null && widget.allowedExtensions!.isNotEmpty) {
      return widget.allowedExtensions!.map((e) => e.value).toList();
    }
    return FilePurposeConfig.of(widget.purpose).allowedExtensionStrings;
  }

  Future<void> _pickFiles() async {
    final config = FilePurposeConfig.of(widget.purpose);

    try {
      final result = await FilePicker.pickFiles(
        allowMultiple: widget.allowMultiple,
        type: FileType.custom,
        allowedExtensions: _allowedExtensions,
      );

      if (result == null || result.files.isEmpty) return;

      final remainingSlots = widget.allowMultiple
          ? config.maxBulkFiles - (_uploadedFiles.length + _activeUploads.length)
          : 1;

      if (widget.allowMultiple && remainingSlots <= 0) {
        AppSnackBar.showError(
          'Maximum ${config.maxBulkFiles} files allowed for ${widget.label}',
        );
        return;
      }

      final filesToProcess = widget.allowMultiple
          ? result.files.take(remainingSlots).toList()
          : [result.files.first];

      if (widget.allowMultiple && result.files.length > remainingSlots) {
        AppSnackBar.showWarning(
          'Only ${filesToProcess.length} file(s) added (limit: ${config.maxBulkFiles})',
        );
      }

      for (final f in filesToProcess) {
        if (f.path == null) continue;

        final file = File(f.path!);
        final maxBytes = widget.maxSizeMB * 1024 * 1024;

        if (f.size > maxBytes) {
          AppSnackBar.showError('${f.name} exceeds ${widget.maxSizeMB} MB limit');
          continue;
        }

        final ext = p.extension(file.path).replaceAll('.', '').toLowerCase();
        if (_allowedExtensions.isNotEmpty && !_allowedExtensions.contains(ext)) {
          AppSnackBar.showError('${f.name} has invalid file type (allowed: ${_allowedExtensions.join(", ")})');
          continue;
        }

        if (!widget.allowMultiple) {
          for (final tid in _activeUploads.keys) {
            UploadService.instance.removeTask(tid);
          }
          _activeUploads.clear();
        }

        final taskId = UploadService.instance.startUpload(
          file: file,
          purpose: widget.purpose,
          fileName: f.name,
        );

        final task = UploadService.instance.getTask(taskId);
        if (task != null) {
          setState(() {
            _activeUploads[taskId] = task;
          });
        }
      }
    } catch (e) {
      AppSnackBar.showError('File selection failed: $e');
    }
  }

  void _retryUpload(String taskId) {
    UploadService.instance.retryUpload(taskId);
  }

  void _removeItem(dynamic item) {
    if (item is UploadTask) {
      UploadService.instance.removeTask(item.taskId);
      setState(() {
        _activeUploads.remove(item.taskId);
      });
    } else if (item is FileModel) {
      setState(() {
        _uploadedFiles.removeWhere((f) => f.id == item.id);
      });
      _notifyChanged();
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  IconData _getFileIcon(String fileName, FileExtension ext) {
    if (ext.isImage) return Icons.image_outlined;
    if (ext.isVideo) return Icons.play_circle_outline_rounded;
    if (ext.isAudio) return Icons.audiotrack_outlined;
    if (ext == FileExtension.pdf) return Icons.picture_as_pdf_outlined;
    if (ext == FileExtension.xls || ext == FileExtension.xlsx) return Icons.table_chart_outlined;
    if (ext == FileExtension.doc || ext == FileExtension.docx) return Icons.description_outlined;
    if (ext.isArchive) return Icons.folder_zip_outlined;
    return Icons.insert_drive_file_outlined;
  }

  Widget _buildFileItem(BuildContext context, dynamic item) {
    final bool isUploading = item is UploadTask;
    final String fileName = isUploading ? item.fileName : (item as FileModel).fileName;
    final int sizeBytes = isUploading ? item.totalBytes : (item as FileModel).sizeBytes;
    final FileExtension ext = isUploading
        ? FileExtension.fromFileName(item.fileName)
        : (item as FileModel).extension;

    String subtitle = _formatBytes(sizeBytes);
    if (isUploading) {
      if (item.status == UploadStatus.uploading) {
        final percent = (item.progress * 100).toStringAsFixed(0);
        subtitle = 'Uploading $percent% • ${_formatBytes(item.uploadedBytes)} of ${_formatBytes(item.totalBytes)}';
      } else if (item.status == UploadStatus.pending) {
        subtitle = 'Queued...';
      } else if (item.status == UploadStatus.failed) {
        subtitle = item.error ?? 'Upload failed';
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isUploading && item.status == UploadStatus.failed
                ? AppColors.error(context).withValues(alpha: 0.5)
                : AppColors.outlineVariant(context).withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer(context),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getFileIcon(fileName, ext),
                      color: AppColors.primary(context),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.bodyMedium(
                          fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          fontWeight: FontWeight.w600,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: isUploading && item.status == UploadStatus.failed
                                ? AppColors.error(context)
                                : AppColors.onSurfaceVariant(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildItemActions(context, item),
                ],
              ),
            ),
            if (isUploading && item.status == UploadStatus.uploading)
              LinearProgressIndicator(
                value: item.progress > 0 ? item.progress : null,
                minHeight: 3,
                backgroundColor: AppColors.surfaceContainerLow(context),
                color: AppColors.primary(context),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemActions(BuildContext context, dynamic item) {
    if (item is FileModel) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.download_rounded),
            iconSize: 20,
            color: AppColors.primary(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Download file',
            onPressed: () {
              DownloadService.instance.startDownload(
                item.id,
                fileName: item.fileName,
              );
              AppSnackBar.showSuccess('Download started: ${item.fileName}');
            },
          ),
          if (widget.enabled) ...[
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              iconSize: 20,
              color: AppColors.error(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              tooltip: 'Remove',
              onPressed: () => _removeItem(item),
            ),
          ],
        ],
      );
    }

    final task = item as UploadTask;
    if (task.status == UploadStatus.failed) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.replay_rounded),
            iconSize: 20,
            color: AppColors.primary(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Retry upload',
            onPressed: widget.enabled ? () => _retryUpload(task.taskId) : null,
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.close_rounded),
            iconSize: 20,
            color: AppColors.onSurfaceVariant(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Remove',
            onPressed: widget.enabled ? () => _removeItem(task) : null,
          ),
        ],
      );
    }

    return IconButton(
      icon: const Icon(Icons.close_rounded),
      iconSize: 20,
      color: AppColors.onSurfaceVariant(context),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
      tooltip: 'Cancel upload',
      onPressed: widget.enabled ? () => _removeItem(task) : null,
    );
  }

  bool get _shouldShowDropzone {
    if (!widget.enabled) return false;
    if (widget.allowMultiple) {
      final config = FilePurposeConfig.of(widget.purpose);
      return (_uploadedFiles.length + _activeUploads.length) < config.maxBulkFiles;
    }
    return _uploadedFiles.isEmpty && _activeUploads.isEmpty;
  }

  Widget _buildDropzone() {
    if (!_shouldShowDropzone) return const SizedBox.shrink();

    final color = AppColors.primary(context);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        focusNode: widget.focusNode,
        borderRadius: BorderRadius.circular(12),
        onTap: _pickFiles,
        child: CustomPaint(
          painter: _DashedBorderPainter(color: color.withValues(alpha: 0.4)),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_upload_outlined, color: color, size: 26),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.bodyMedium(
                      widget.allowMultiple ? 'Click to select files' : 'Click to select file',
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Max ${widget.maxSizeMB} MB • ${_allowedExtensions.map((e) => e.toUpperCase()).join(", ")}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFileList() {
    final List<dynamic> allItems = [];
    allItems.addAll(_uploadedFiles);
    allItems.addAll(_activeUploads.values);

    if (allItems.isEmpty) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: allItems.map((item) => _buildFileItem(context, item)).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.label,
      button: true,
      enabled: widget.enabled,
      child: AppInputField(
        label: widget.label,
        isRequired: widget.isRequired,
        enabled: widget.enabled,
        errorText: widget.errorText,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDropzone(),
            if (_uploadedFiles.isNotEmpty || _activeUploads.isNotEmpty) ...[
              if (_shouldShowDropzone) const SizedBox(height: 12),
              _buildFileList(),
            ],
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 6.0;
    const dashSpace = 4.0;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(12),
        ),
      );

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
