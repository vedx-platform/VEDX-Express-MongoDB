import 'package:vedx_frontend/features/academic_period/data/enums/academic_period_status.dart';
import 'package:vedx_frontend/features/membership/data/enums/membership_status.dart';
import 'package:vedx_frontend/features/membership/data/models/membership_mini_model.dart';
import 'package:vedx_frontend/features/organization/data/enums/organization_status.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class AcademicPeriodModel {
  final String id;
  final OrganizationMiniModel? organization;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final AcademicPeriodStatus status;
  final MembershipMiniModel? createdBy;
  final MembershipMiniModel? updatedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AcademicPeriodModel({
    required this.id,
    this.organization,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
  });

  /// Convenience getter for the organization ID
  String get organizationId => organization?.id ?? '';

  factory AcademicPeriodModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);

    DateTime? parseDate(dynamic d) {
      if (d == null) return null;
      if (d is DateTime) return d;
      return DateTime.tryParse(d.toString());
    }

    final orgRaw = m['organization'] ?? m['organizationId'];
    final createdByRaw = m['createdBy'];
    final updatedByRaw = m['updatedBy'];

    return AcademicPeriodModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      organization: orgRaw != null
          ? (orgRaw is Map
                ? OrganizationMiniModel.fromJson(orgRaw)
                : OrganizationMiniModel(
                    id: orgRaw.toString(),
                    name: '',
                    code: '',
                    status: OrganizationStatus.active,
                  ))
          : null,
      name: JsonUtils.getString(m, 'name') ?? '',
      startDate: parseDate(m['startDate']) ?? DateTime.now(),
      endDate: parseDate(m['endDate']) ?? DateTime.now(),
      status: AcademicPeriodStatus.fromValue(JsonUtils.getString(m, 'status')),
      createdBy: createdByRaw != null
          ? (createdByRaw is Map
                ? MembershipMiniModel.fromJson(createdByRaw)
                : MembershipMiniModel(
                    id: createdByRaw.toString(),
                    name: '',
                    code: '',
                    status: MembershipStatus.active,
                  ))
          : null,
      updatedBy: updatedByRaw != null
          ? (updatedByRaw is Map
                ? MembershipMiniModel.fromJson(updatedByRaw)
                : MembershipMiniModel(
                    id: updatedByRaw.toString(),
                    name: '',
                    code: '',
                    status: MembershipStatus.active,
                  ))
          : null,
      createdAt: parseDate(m['createdAt']),
      updatedAt: parseDate(m['updatedAt']),
    );
  }

  factory AcademicPeriodModel.mock() {
    return AcademicPeriodModel(
      id: '0',
      organization: OrganizationMiniModel.mock(),
      name: 'Loading...',
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 365)),
      status: AcademicPeriodStatus.upcoming,
    );
  }

  Map<String, dynamic> toFormMap() {
    return {
      'id': id,
      'organization': organization,
      'name': name,
      'startDate': startDate,
      'endDate': endDate,
      'status': status,
    };
  }
}
