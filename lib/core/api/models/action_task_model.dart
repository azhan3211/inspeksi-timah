import '../../utils/json_utils.dart';
import 'action_task_update_model.dart';
import 'area_model.dart';
import 'inspection_report_model.dart';
import 'supervisor_review_model.dart';
import 'user_model.dart';

class ActionTaskModel {
  const ActionTaskModel({
    required this.id,
    required this.areaId,
    required this.inspectionReportId,
    required this.supervisorReviewId,
    required this.assignedById,
    this.assignedToId,
    required this.priority,
    required this.status,
    this.dueDate,
    required this.instructions,
    this.acknowledgedAt,
    this.completedAt,
    this.area,
    this.inspectionReport,
    this.supervisorReview,
    this.assignedBy,
    this.assignedTo,
    this.updates = const [],
  });

  final int id;
  final int areaId;
  final int? inspectionReportId;
  final int? supervisorReviewId;
  final int assignedById;
  final int? assignedToId;
  final String priority;
  final String status;
  final DateTime? dueDate;
  final String instructions;
  final DateTime? acknowledgedAt;
  final DateTime? completedAt;
  final AreaModel? area;
  final InspectionReportModel? inspectionReport;
  final SupervisorReviewModel? supervisorReview;
  final UserModel? assignedBy;
  final UserModel? assignedTo;
  final List<ActionTaskUpdateModel> updates;

  factory ActionTaskModel.fromJson(Map<String, dynamic> json) => ActionTaskModel(
        id: json['id'] as int,
        areaId: json['area_id'] as int,
        inspectionReportId: JsonUtils.asInt(json['inspection_report_id']),
        supervisorReviewId: JsonUtils.asInt(json['supervisor_review_id']),
        assignedById: _resolveUserId(json['assigned_by']) ?? 0,
        assignedToId: _resolveUserId(json['assigned_to']),
        priority: json['priority'] as String,
        status: json['status'] as String,
        dueDate: JsonUtils.asDate(json['due_date']),
        instructions: json['instructions'] as String,
        acknowledgedAt: JsonUtils.asDate(json['acknowledged_at']),
        completedAt: JsonUtils.asDate(json['completed_at']),
        area: _parseArea(json['area']),
        inspectionReport: _parseInspectionReport(json['inspection_report']),
        supervisorReview: _parseSupervisorReview(json['supervisor_review']),
        assignedBy: _parseUser(json['assigned_by_user'] ?? json['assigned_by']),
        assignedTo: _parseUser(json['assigned_to_user'] ?? json['assigned_to']),
        updates: JsonUtils.asMapList(json['updates'])
            .map(ActionTaskUpdateModel.fromJson)
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'area_id': areaId,
        'inspection_report_id': inspectionReportId,
        'supervisor_review_id': supervisorReviewId,
        'assigned_by': assignedById,
        'assigned_to': assignedToId,
        'priority': priority,
        'status': status,
        'due_date': dueDate?.toIso8601String(),
        'instructions': instructions,
        'acknowledged_at': acknowledgedAt?.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
        if (area != null) 'area': area!.toJson(),
        if (inspectionReport != null) 'inspection_report': inspectionReport!.toJson(),
        if (supervisorReview != null) 'supervisor_review': supervisorReview!.toJson(),
        if (assignedBy != null) 'assigned_by_user': assignedBy!.toJson(),
        if (assignedTo != null) 'assigned_to_user': assignedTo!.toJson(),
        'updates': updates.map((update) => update.toJson()).toList(),
      };

  static int? _resolveUserId(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map != null) {
      return UserModel.fromJson(map).id;
    }
    return JsonUtils.asInt(value);
  }

  static AreaModel? _parseArea(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map == null) return null;
    return AreaModel.fromJson(map);
  }

  static InspectionReportModel? _parseInspectionReport(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map == null) return null;
    return InspectionReportModel.fromJson(map);
  }

  static SupervisorReviewModel? _parseSupervisorReview(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map == null) return null;
    return SupervisorReviewModel.fromJson(map);
  }

  static UserModel? _parseUser(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map == null) return null;
    return UserModel.fromJson(map);
  }
}
