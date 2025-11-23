import '../../utils/json_utils.dart';
import 'user_model.dart';

class SupervisorReviewModel {
  const SupervisorReviewModel({
    required this.id,
    required this.inspectionReportId,
    required this.supervisorId,
    required this.decision,
    this.notes,
    this.reviewedAt,
    this.supervisor,
  });

  final int id;
  final int inspectionReportId;
  final int supervisorId;
  final String decision;
  final String? notes;
  final DateTime? reviewedAt;
  final UserModel? supervisor;

  factory SupervisorReviewModel.fromJson(Map<String, dynamic> json) => SupervisorReviewModel(
        id: JsonUtils.asInt(json['id']) ?? 0,
        inspectionReportId: JsonUtils.asInt(json['inspection_report_id']) ?? 0,
        supervisorId: JsonUtils.asInt(json['supervisor_id']) ?? 0,
        decision: (json['decision'] ?? '').toString(),
        notes: json['notes'] as String?,
        reviewedAt: JsonUtils.asDate(json['reviewed_at']),
        supervisor: _parseSupervisor(json['supervisor']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'inspection_report_id': inspectionReportId,
        'supervisor_id': supervisorId,
        'decision': decision,
        'notes': notes,
        'reviewed_at': reviewedAt?.toIso8601String(),
        if (supervisor != null) 'supervisor': supervisor!.toJson(),
      };

  static UserModel? _parseSupervisor(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map == null) return null;
    return UserModel.fromJson(map);
  }
}
