import 'package:vedx_frontend/shared/utils/json_utils.dart';

class UpdateAcademicPeriodRequest {
  final String? name;
  final DateTime? startDate;
  final DateTime? endDate;

  const UpdateAcademicPeriodRequest({
    this.name,
    this.startDate,
    this.endDate,
  });

  factory UpdateAcademicPeriodRequest.fromForm(Map<String, dynamic> form) {
    DateTime? parseDate(dynamic d) {
      if (d == null) return null;
      if (d is DateTime) return d;
      return DateTime.tryParse(d.toString());
    }

    final name = JsonUtils.getString(form, 'name');
    final startDate = parseDate(form['startDate']);
    final endDate = parseDate(form['endDate']);

    return UpdateAcademicPeriodRequest(
      name: name,
      startDate: startDate,
      endDate: endDate,
    );
  }

  String? validate() {
    if (name != null && name!.trim().isEmpty) return 'Name cannot be empty.';
    if (name != null && name!.trim().length > 100) return 'Name must not exceed 100 characters.';
    if (startDate != null && endDate != null && !endDate!.isAfter(startDate!)) {
      return 'End date must be after start date.';
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return JsonUtils.removeNulls({
      if (name != null) 'name': name!.trim(),
      if (startDate != null) 'startDate': startDate!.toIso8601String(),
      if (endDate != null) 'endDate': endDate!.toIso8601String(),
    });
  }
}
