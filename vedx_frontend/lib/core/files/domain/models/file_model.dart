import 'package:vedx_frontend/core/files/domain/enums/file_extension.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_status.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_visibility.dart';
import 'package:vedx_frontend/core/api/api_endpoints.dart';

class FileModel {
  final String id;
  final String originalName;
  final String purpose;
  final String ownerScope;
  final String? ownerUserId;
  final String? ownerOrganizationId;
  final FileExtension extension;
  final int sizeBytes;
  final FileVisibility visibility;
  final FileStatus status;
  final Map<String, dynamic> metadata;
  final String? url;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? expiresAt;

  // Standardized ergonomic getters
  String get fileName => originalName;
  String get mimeType => extension.mimeType;
  int get size => sizeBytes;
  String get sizeMB => (sizeBytes / (1024 * 1024)).toStringAsFixed(1);
  String get key => (metadata['key'] as String?) ?? id;

  const FileModel({
    required this.id,
    this.originalName = '',
    this.purpose = 'USER_DOCUMENT',
    this.ownerScope = 'USER',
    this.ownerUserId,
    this.ownerOrganizationId,
    this.extension = FileExtension.unknown,
    this.sizeBytes = 0,
    this.visibility = FileVisibility.private,
    this.status = FileStatus.uploaded,
    this.metadata = const {},
    this.url,
    this.createdAt,
    this.updatedAt,
    this.expiresAt,
  });

  factory FileModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['_id']) as String? ?? '';
    final originalName =
        (json['originalName'] ?? json['fileName'] ?? json['name'] ?? '') as String;
    final mimeStr = (json['mimeType'] ??
        json['declaredMimeType'] ??
        json['verifiedMimeType'] ??
        '') as String;
    final size = (json['sizeBytes'] ??
        json['size'] ??
        json['totalAccountedSizeBytes'] ??
        0) as int;
    final url = json['url'] as String?;
    final extStr = (json['extension'] ?? '') as String;

    FileExtension resolvedExt = FileExtension.unknown;
    if (extStr.isNotEmpty) {
      resolvedExt = FileExtension.fromExtension(extStr);
    }
    if (resolvedExt == FileExtension.unknown && mimeStr.isNotEmpty) {
      resolvedExt = FileExtension.fromMime(mimeStr);
    }
    if (resolvedExt == FileExtension.unknown && originalName.isNotEmpty) {
      resolvedExt = FileExtension.fromFileName(originalName);
    }
    if (resolvedExt == FileExtension.unknown && url != null && url.isNotEmpty) {
      resolvedExt = FileExtension.fromFileName(url);
    }

    return FileModel(
      id: id,
      originalName: originalName,
      purpose: (json['purpose'] as String?) ?? 'USER_DOCUMENT',
      ownerScope: (json['ownerScope'] as String?) ?? 'USER',
      ownerUserId: json['ownerUserId'] as String?,
      ownerOrganizationId: json['ownerOrganizationId'] as String?,
      extension: resolvedExt,
      sizeBytes: size,
      visibility: json['visibility'] != null
          ? FileVisibility.fromString(json['visibility'])
          : FileVisibility.private,
      status: json['status'] != null
          ? FileStatus.fromString(json['status'])
          : FileStatus.uploaded,
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : const {},
      url: url,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'originalName': originalName,
      'purpose': purpose,
      'ownerScope': ownerScope,
      if (ownerUserId != null) 'ownerUserId': ownerUserId,
      if (ownerOrganizationId != null) 'ownerOrganizationId': ownerOrganizationId,
      'extension': extension.value,
      'mimeType': extension.mimeType,
      'sizeBytes': sizeBytes,
      'visibility': visibility.value,
      'status': status.value,
      'metadata': metadata,
      if (url != null) 'url': url,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      if (expiresAt != null) 'expiresAt': expiresAt!.toIso8601String(),
    };
  }

  static FileModel? fromAny(dynamic value) {
    if (value == null) return null;
    if (value is FileModel) return value;
    if (value is Map<String, dynamic>) {
      return FileModel.fromJson(value);
    }
    if (value is String) {
      final isUrl = value.startsWith('http://') || value.startsWith('https://');
      return FileModel(
        id: isUrl ? '' : value,
        originalName: '',
        extension: isUrl ? FileExtension.fromFileName(value) : FileExtension.unknown,
        sizeBytes: 0,
        visibility: FileVisibility.public,
        status: FileStatus.uploaded,
        url: isUrl ? value : null,
      );
    }
    throw Exception('Invalid FileModel value: $value');
  }

  static List<FileModel> listFrom(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => fromAny(e)!).toList();
    }
    final single = fromAny(value);
    return single != null ? [single] : [];
  }

  String getResizedUrl({int? width, int? height, String? fit}) {
    if (url != null && url!.isNotEmpty) return url!;
    return ApiEndpoints.files.preview(id);
  }
}
