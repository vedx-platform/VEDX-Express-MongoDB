import 'package:flutter/material.dart';
import 'package:vedx_frontend/features/campus/data/enums/working_day.dart';
import 'package:vedx_frontend/shared/utils/date_utils.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

/// Strongly typed request payload for updating campus schedule settings.
class UpdateCampusScheduleRequest {
  final List<WorkingDay>? workingDays;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final bool? hasAssembly;
  final bool? isShiftBased;

  const UpdateCampusScheduleRequest({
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
