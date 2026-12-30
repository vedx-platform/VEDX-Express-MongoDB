import 'package:flutter/material.dart';
import 'package:vedx_frontend/core/files/domain/models/file_model.dart';
import 'package:vedx_frontend/features/campus/data/enums/campus_facility.dart';

import 'package:vedx_frontend/features/campus/data/enums/working_day.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/user/data/enums/country_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/district_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/state_enum.dart';
import 'package:vedx_frontend/shared/utils/date_utils.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class CampusAddressRequest {
  final String? line;
  final String? landmark;
  final String? city;
  final DistrictEnum? district;
  final StateEnum? state;
  final CountryEnum? country;
  final String? pincode;

  const CampusAddressRequest({
    this.line,
    this.landmark,
    this.city,
    this.district,
    this.state,
    this.country,
    this.pincode,
  });

  Map<String, dynamic> toJson() {
    return JsonUtils.removeNulls({
      'line': line,
      'landmark': landmark,
      'city': city,
      'district': district?.value,
      'state': state?.value,
      'country': country?.value,
      'pincode': pincode,
    });
  }
}

class CampusScheduleRequest {
  final List<WorkingDay>? workingDays;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final bool? hasAssembly;
  final bool? isShiftBased;

  const CampusScheduleRequest({
    this.workingDays,
    this.startTime,
    this.endTime,
    this.hasAssembly,
    this.isShiftBased,
  });

  Map<String, dynamic> toJson() {
    return JsonUtils.removeNulls({
      'workingDays': workingDays?.map((e) => e.value).toList(),
      'startTime': AppDateUtils.formatTimeOfDay24h(startTime),
      'endTime': AppDateUtils.formatTimeOfDay24h(endTime),
      'hasAssembly': hasAssembly,
      'isShiftBased': isShiftBased,
    });
  }
}

/// Strongly typed request payload for creating a Campus.
class CreateCampusRequest {
  final String name;
  final String code;
  final String organizationId;

  final DateTime? establishedAt;
  final String? logoId;
  final List<String>? imageIds;
  final CampusAddressRequest? address;
  final CampusScheduleRequest? schedule;
  final List<CampusFacility>? facilities;

  const CreateCampusRequest({
    required this.name,
    required this.code,
    required this.organizationId,
    this.establishedAt,
    this.logoId,
    this.imageIds,
    this.address,
    this.schedule,
    this.facilities,
  });

  /// Safely constructs a [CreateCampusRequest] from flat native form values map.
  factory CreateCampusRequest.fromForm(Map<String, dynamic> form) {
    final name = form['name'] as String? ?? '';
    final code = form['code'] as String? ?? '';
    final org = form['organization'] as OrganizationMiniModel?;
    final organizationId = org?.id ?? '';

    final logo = FileModel.fromAny(form['logo']);
    final logoId = logo?.id;

    final coverImages = FileModel.listFrom(form['coverImages']);
    final imageIds = coverImages.isEmpty ? null : coverImages.map((e) => e.id).toList();

    final address = CampusAddressRequest(
      line: form['address.line'] as String?,
      landmark: form['address.landmark'] as String?,
      city: form['address.city'] as String?,
      district: form['address.district'] as DistrictEnum?,
      state: form['address.state'] as StateEnum?,
      country: form['address.country'] as CountryEnum?,
      pincode: form['address.pincode'] as String?,
    );

    final schedule = CampusScheduleRequest(
      workingDays: form['schedule.workingDays'] as List<WorkingDay>?,
      startTime: form['schedule.startTime'] is TimeOfDay
          ? form['schedule.startTime'] as TimeOfDay
          : AppDateUtils.parse24hTime(form['schedule.startTime'] as String?),
      endTime: form['schedule.endTime'] is TimeOfDay
          ? form['schedule.endTime'] as TimeOfDay
          : AppDateUtils.parse24hTime(form['schedule.endTime'] as String?),
      hasAssembly: form['schedule.hasAssembly'] as bool?,
      isShiftBased: form['schedule.isShiftBased'] as bool?,
    );

    final facilities = form['facilities'] as List<CampusFacility>?;

    return CreateCampusRequest(
      name: name,
      code: code,
      organizationId: organizationId,
      establishedAt: form['establishedAt'] is DateTime
          ? form['establishedAt'] as DateTime
          : AppDateUtils.tryParse(form['establishedAt']?.toString()),
      logoId: logoId,
      imageIds: imageIds,
      address: address,
      schedule: schedule,
      facilities: facilities,
    );
  }

  /// Pre-flight domain validation logic. Returns error message if invalid, null if valid.
  String? validate() {
    if (name.trim().isEmpty) return 'Campus name is required.';
    if (code.trim().isEmpty) return 'Campus code is required.';
    if (organizationId.trim().isEmpty) return 'Organization is required.';
    return null;
  }

  /// Serializes request to clean JSON for API POST request.
  Map<String, dynamic> toJson() {
    return JsonUtils.removeNulls({
      'name': name.trim(),
      'code': code.trim(),
      'organizationId': organizationId.trim(),
      'establishedAt': establishedAt?.toIso8601String(),
      'logoId': logoId,
      'imageIds': imageIds,
      'address': address?.toJson(),
      'schedule': schedule?.toJson(),
      'facilities': facilities?.map((e) => e.value).toList(),
    });
  }
}

