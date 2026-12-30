import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class CreateAcademicPeriodRequest {
  final String name;
  final String organizationId;
  final DateTime startDate;
  final DateTime endDate;

  const CreateAcademicPeriodRequest({
    required this.name,
    required this.organizationId,
    required this.startDate,
    required this.endDate,
  });

  factory CreateAcademicPeriodRequest.fromForm(Map<String, dynamic> form) {
    final name = JsonUtils.getString(form, 'name') ?? '';

    final orgVal = form['organization'];
    final organizationId = (() {
      if (orgVal is OrganizationMiniModel) return orgVal.id;
      if (orgVal is String) return orgVal;
      return form['organizationId']?.toString() ?? '';
    })();

    DateTime? parseDate(dynamic d) {
      if (d == null) return null;
      if (d is DateTime) return d;
      return DateTime.tryParse(d.toString());
    }

    final startDate = parseDate(form['startDate']) ?? DateTime.now();
    final endDate = parseDate(form['endDate']) ?? DateTime.now();

    return CreateAcademicPeriodRequest(
      name: name,
      organizationId: organizationId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  String? validate() {
    if (name.trim().isEmpty) return 'Name is required.';
    if (name.trim().length > 100) return 'Name must not exceed 100 characters.';
    if (organizationId.trim().isEmpty) return 'Organization is required.';
    if (!endDate.isAfter(startDate)) return 'End date must be after start date.';
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name.trim(),
      'organizationId': organizationId.trim(),
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
    };
  }
}
