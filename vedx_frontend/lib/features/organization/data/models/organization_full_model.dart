import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/organization/data/enums/organization_status.dart';
import 'package:vedx_frontend/features/organization/data/enums/organization_type_enum.dart';
import 'package:vedx_frontend/features/organization/data/enums/delivery_mode_enum.dart';
import 'package:vedx_frontend/core/files/domain/models/file_model.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_extension.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_visibility.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_status.dart';
import 'package:vedx_frontend/features/user/data/models/user_mini_model.dart';

class OrganizationFullModel {
  final String id;
  final String name;
  final String code;
  final String? logoUrl;
  final OrganizationType type;
  final DeliveryMode deliveryMode;
  final OrganizationStatus status;
  final bool verified;

  final DateTime? establishedAt;
  final String? description;

  final String? tagline;
  final FileModel? logo;
  final List<FileModel> coverImages;

  final String? verificationNotes;
  final UserMiniModel? createdBy;
  final UserMiniModel? updatedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  OrganizationFullModel({
    required this.id,
    required this.name,
    required this.code,
    this.logoUrl,
    required this.type,
    this.deliveryMode = DeliveryMode.onsite,
    required this.status,
    required this.verified,
    this.establishedAt,
    this.description,
    this.tagline,
    this.logo,
    this.coverImages = const [],
    this.verificationNotes,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory OrganizationFullModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);

    // Parse logo safely
    final logoId = m['logoId'];
    final logoUrl = m['logoUrl'];
    FileModel? parsedLogo;

    if (logoId != null && logoId.toString().isNotEmpty) {
      parsedLogo = FileModel(
        id: logoId.toString(),
        extension: FileExtension.unknown,
        visibility: FileVisibility.public,
        status: FileStatus.uploaded,
        url: logoUrl?.toString() ?? '',
      );
    } else if (logoUrl != null && logoUrl.toString().isNotEmpty) {
      parsedLogo = FileModel.fromAny(logoUrl);
    } else if (m['logo'] != null) {
      parsedLogo = FileModel.fromAny(m['logo']);
    }

    // Parse cover images
    final coverIds = m['coverIds'] as List?;
    final coverUrls = m['coverUrls'] as List?;
    final List<FileModel> parsedCovers = [];

    if (coverIds != null && coverIds.isNotEmpty) {
      for (int i = 0; i < coverIds.length; i++) {
        final id = coverIds[i].toString();
        final url = (coverUrls != null && i < coverUrls.length)
            ? coverUrls[i].toString()
            : '';
        parsedCovers.add(
          FileModel(
            id: id,
            extension: FileExtension.unknown,
            visibility: FileVisibility.public,
            status: FileStatus.uploaded,
            url: url,
          ),
        );
      }
    } else if (m['coverImages'] != null) {
      parsedCovers.addAll(FileModel.listFrom(m['coverImages']));
    }

    return OrganizationFullModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      code: JsonUtils.getString(m, 'code') ?? '',
      logoUrl: JsonUtils.getString(m, 'logoUrl'),
      type: OrganizationType.fromValue(m['type']),
      deliveryMode: DeliveryMode.fromValue(m['deliveryMode']),
      status: OrganizationStatus.fromValue(m['status']),
      verified: m['verified'] ?? false,
      establishedAt: JsonUtils.getDateTime(m, 'establishedAt'),
      description: JsonUtils.getString(m, 'description'),
      tagline: m['tagline'],
      logo: parsedLogo,
      coverImages: parsedCovers,
      verificationNotes: JsonUtils.getString(m, 'verificationNotes'),
      createdBy: m['createdBy'] != null
          ? UserMiniModel.fromJson(m['createdBy'])
          : null,
      updatedBy: m['updatedBy'] != null
          ? UserMiniModel.fromJson(m['updatedBy'])
          : null,
      createdAt: JsonUtils.getDateTime(m, 'createdAt'),
      updatedAt: JsonUtils.getDateTime(m, 'updatedAt'),
      deletedAt: JsonUtils.getDateTime(m, 'deletedAt'),
    );
  }

  /// Converts a model instance into a map for populating initial values in the form.
  Map<String, dynamic> toFormMap() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'type': type,
      'deliveryMode': deliveryMode,
      'status': status,
      'establishedAt': establishedAt,
      'description': description,
      'tagline': tagline,
      'logo': logo,
      'coverImages': coverImages,
    };
  }
}
