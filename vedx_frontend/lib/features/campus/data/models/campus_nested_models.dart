import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/campus/data/enums/working_day.dart';

class CampusScheduleModel {
  final List<WorkingDay> workingDays;
  final String? startTime;
  final String? endTime;
  final bool hasAssembly;
  final bool isShiftBased;

  CampusScheduleModel({
    this.workingDays = const [],
    this.startTime,
    this.endTime,
    this.hasAssembly = true,
    this.isShiftBased = false,
  });

  factory CampusScheduleModel.fromJson(dynamic json) {
    if (json == null) return CampusScheduleModel();
    final m = JsonUtils.toMap(json);
    return CampusScheduleModel(
      workingDays:
          (m['workingDays'] as List?)
              ?.map((e) => WorkingDay.fromValue(e?.toString()))
              .whereType<WorkingDay>()
              .toList() ??
          [],
      startTime: JsonUtils.getString(m, 'startTime'),
      endTime: JsonUtils.getString(m, 'endTime'),
      hasAssembly: JsonUtils.getBool(m, 'hasAssembly', defaultValue: true),
      isShiftBased: JsonUtils.getBool(m, 'isShiftBased'),
    );
  }
}

class CampusStatisticsModel {
  final int totalMembershipsCount;
  final int studentsCount;
  final int teachersCount;
  final int staffCount;
  final int activeMembershipsCount;
  final int inactiveMembershipsCount;
  final int suspendedMembershipsCount;
  final num annualRevenue;
  final num annualExpenses;
  final num feesCollected;
  final num pendingFees;
  final num averageAttendanceRate;
  final int classroomsCount;

  CampusStatisticsModel({
    this.totalMembershipsCount = 0,
    this.studentsCount = 0,
    this.teachersCount = 0,
    this.staffCount = 0,
    this.activeMembershipsCount = 0,
    this.inactiveMembershipsCount = 0,
    this.suspendedMembershipsCount = 0,
    this.annualRevenue = 0,
    this.annualExpenses = 0,
    this.feesCollected = 0,
    this.pendingFees = 0,
    this.averageAttendanceRate = 0,
    this.classroomsCount = 0,
  });

  factory CampusStatisticsModel.fromJson(dynamic json) {
    if (json == null) return CampusStatisticsModel();
    final m = JsonUtils.toMap(json);
    return CampusStatisticsModel(
      totalMembershipsCount: JsonUtils.getInt(m, 'totalMembershipsCount') ?? 0,
      studentsCount: JsonUtils.getInt(m, 'studentsCount') ?? 0,
      teachersCount: JsonUtils.getInt(m, 'teachersCount') ?? 0,
      staffCount: JsonUtils.getInt(m, 'staffCount') ?? 0,
      activeMembershipsCount:
          JsonUtils.getInt(m, 'activeMembershipsCount') ?? 0,
      inactiveMembershipsCount:
          JsonUtils.getInt(m, 'inactiveMembershipsCount') ?? 0,
      suspendedMembershipsCount:
          JsonUtils.getInt(m, 'suspendedMembershipsCount') ?? 0,
      annualRevenue: JsonUtils.getDouble(m, 'annualRevenue') ?? 0,
      annualExpenses: JsonUtils.getDouble(m, 'annualExpenses') ?? 0,
      feesCollected: JsonUtils.getDouble(m, 'feesCollected') ?? 0,
      pendingFees: JsonUtils.getDouble(m, 'pendingFees') ?? 0,
      averageAttendanceRate:
          JsonUtils.getDouble(m, 'averageAttendanceRate') ?? 0,
      classroomsCount: JsonUtils.getInt(m, 'classroomsCount') ?? 0,
    );
  }
}
