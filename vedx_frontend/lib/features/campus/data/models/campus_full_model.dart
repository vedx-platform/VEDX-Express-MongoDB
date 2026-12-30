import 'package:vedx_frontend/core/files/domain/enums/file_status.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_visibility.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_extension.dart';
import 'package:vedx_frontend/core/files/domain/models/file_model.dart';
import 'package:vedx_frontend/features/campus/data/enums/campus_facility.dart';
import 'package:vedx_frontend/features/campus/data/enums/campus_status.dart';
import 'package:vedx_frontend/features/campus/data/enums/working_day.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_nested_models.dart';
import 'package:vedx_frontend/features/membership/data/models/membership_mini_model.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/user/data/enums/country_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/district_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/state_enum.dart';
import 'package:vedx_frontend/features/user/data/models/address_model.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class CampusFullModel {
  final String id;
  final String name;
  final String code;
  final CampusStatus status;
  final bool isPrimary;
  final String? logoUrl;
  final OrganizationMiniModel? organization;
  final DateTime? establishedAt;
  final List<String> facilities;

  final String? logoId;
  final List<String> imageIds;
  final List<String> imageUrls;
  final AddressModel? address;
  final CampusScheduleModel? schedule;
  final MembershipMiniModel? createdBy;
  final MembershipMiniModel? updatedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool fullProfile;

  const CampusFullModel({
    required this.id,
    required this.name,
    required this.code,
    required this.status,
    required this.isPrimary,
    this.logoUrl,
    this.organization,
    this.establishedAt,
    this.facilities = const [],
    this.logoId,
    this.imageIds = const [],
    this.imageUrls = const [],
    this.address,
    this.schedule,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.fullProfile = false,
  });

  factory CampusFullModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);

    return CampusFullModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      code: JsonUtils.getString(m, 'code') ?? '',
      status: CampusStatus.fromValue(JsonUtils.getString(m, 'status')),
      isPrimary: JsonUtils.getBool(m, 'isPrimary'),
      logoUrl: JsonUtils.getString(m, 'logoUrl'),
      organization: m['organization'] != null
          ? OrganizationMiniModel.fromJson(m['organization'])
          : null,
      establishedAt: JsonUtils.getDateTime(m, 'establishedAt'),
      facilities: JsonUtils.getStringList(m, 'facilities') ?? [],
      logoId: JsonUtils.getString(m, 'logoId'),
      imageIds: JsonUtils.getStringList(m, 'imageIds') ?? [],
      imageUrls: JsonUtils.getStringList(m, 'imageUrls') ?? [],
      address: m['address'] != null
          ? AddressModel.fromJson(m['address'])
          : null,
      schedule: m['schedule'] != null
          ? CampusScheduleModel.fromJson(m['schedule'])
          : null,
      createdBy: m['createdBy'] != null
          ? MembershipMiniModel.fromJson(m['createdBy'])
          : null,
      updatedBy: m['updatedBy'] != null
          ? MembershipMiniModel.fromJson(m['updatedBy'])
          : null,
      createdAt: JsonUtils.getDateTime(m, 'createdAt'),
      updatedAt: JsonUtils.getDateTime(m, 'updatedAt'),
      fullProfile: JsonUtils.getBool(m, 'fullProfile'),
    );
  }

  /// Converts a model instance into a map for populating initial values in the form.
  Map<String, dynamic> toFormMap() {
    FileModel? logoFile;
    if (logoId != null && logoId!.isNotEmpty) {
      logoFile = FileModel(
        id: logoId!,
        extension: FileExtension.unknown,
        visibility: FileVisibility.public,
        status: FileStatus.uploaded,
        url: logoUrl ?? '',
      );
    }

    final coverFiles = <FileModel>[];
    for (int i = 0; i < imageIds.length; i++) {
      final id = imageIds[i];
      final url = i < imageUrls.length ? imageUrls[i] : '';
      coverFiles.add(
        FileModel(
          id: id,
          extension: FileExtension.unknown,
          visibility: FileVisibility.public,
          status: FileStatus.uploaded,
          url: url,
        ),
      );
    }

    return {
      'id': id,
      'name': name,
      'code': code,
      'organization': organization,
      'status': status,
      'establishedAt': establishedAt,

      // Media
      'logo': logoFile,
      'coverImages': coverFiles,

      // Address
      'address.line': address?.line,
      'address.landmark': address?.landmark,
      'address.city': address?.city,
      'address.district': address?.district ?? DistrictEnum.patna,
      'address.state': address?.state ?? StateEnum.bihar,
      'address.country': address?.country ?? CountryEnum.india,
      'address.pincode': address?.pincode,

      // Schedule settings
      'schedule.workingDays':
          schedule?.workingDays ??
          <WorkingDay>[
            WorkingDay.monday,
            WorkingDay.tuesday,
            WorkingDay.wednesday,
            WorkingDay.thursday,
            WorkingDay.friday,
          ],
      'schedule.startTime': schedule?.startTime ?? '08:00',
      'schedule.endTime': schedule?.endTime ?? '14:00',
      'schedule.hasAssembly': schedule?.hasAssembly ?? true,
      'schedule.isShiftBased': schedule?.isShiftBased ?? false,

      // Facilities
      'facilities': facilities
          .map((f) => CampusFacility.fromValue(f))
          .whereType<CampusFacility>()
          .toList(),
    };
  }
}
