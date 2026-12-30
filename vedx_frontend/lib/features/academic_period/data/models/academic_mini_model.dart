import 'package:vedx_frontend/features/academic_period/data/enums/academic_period_status.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class AcademicMiniModel {
  final String id;
  final String name;
  final AcademicPeriodStatus status;

  const AcademicMiniModel({
    required this.id,
    required this.name,
    required this.status,
  });

  factory AcademicMiniModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return AcademicMiniModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      status: AcademicPeriodStatus.fromValue(JsonUtils.getString(m, 'status')),
    );
  }

  factory AcademicMiniModel.mock() {
    return const AcademicMiniModel(
      id: '0',
      name: 'Loading...',
      status: AcademicPeriodStatus.upcoming,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'status': status.value};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AcademicMiniModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
