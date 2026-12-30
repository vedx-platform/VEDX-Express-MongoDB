import 'package:flutter/material.dart';
import 'package:vedx_frontend/core/files/domain/models/file_model.dart';
import 'package:vedx_frontend/features/campus/data/enums/campus_facility.dart';

import 'package:vedx_frontend/features/campus/data/enums/working_day.dart';
import 'package:vedx_frontend/features/user/data/enums/country_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/district_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/state_enum.dart';
import 'package:vedx_frontend/shared/utils/date_utils.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

import 'package:vedx_frontend/features/campus/data/requests/create_campus_request.dart';

/// Strongly typed request payload for updating an existing Campus (partial patch).
class UpdateCampusRequest {
  final String? name;
  final DateTime? establishedAt;
  final String? logoId;
  final List<String>? imageIds;
  final CampusAddressRequest? address;
  final CampusScheduleRequest? schedule;
  final List<CampusFacility>? facilities;

  const UpdateCampusRequest({
    this.name,
    this.establishedAt,
    this.logoId,
    this.imageIds,
    this.address,
    this.schedule,
    this.facilities,
  });

  /// Safely constructs an [UpdateCampusRequest] from flat native form values map.
  factory UpdateCampusRequest.fromForm(Map<String, dynamic> form) {
    final name = form['name'] as String?;
    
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

    return UpdateCampusRequest(
      name: name,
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
    if (name != null && name!.trim().isEmpty) {
      return 'Campus name cannot be empty.';
    }
    return null;
  }

  /// Serializes request to clean JSON for API PATCH request.
  Map<String, dynamic> toJson() {
    return JsonUtils.removeNulls({
      'name': name?.trim(),
      'establishedAt': establishedAt?.toIso8601String(),
      'logoId': logoId,
      'imageIds': imageIds,
      'address': address?.toJson(),
      'schedule': schedule?.toJson(),
      'facilities': facilities?.map((e) => e.value).toList(),
    });
  }
}

