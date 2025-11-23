import '../../utils/json_utils.dart';
import 'area_model.dart';
import 'inspection_report_model.dart';
import 'user_model.dart';

class InspectorAssignmentModel {
  const InspectorAssignmentModel({
    required this.id,
    required this.areaId,
    required this.inspectorId,
    required this.assignedById,
    required this.frequency,
    required this.startDate,
    this.endDate,
    required this.isActive,
    this.area,
    this.inspector,
    this.assignedByUser,
    this.nextDueReportAt,
    this.isDueNow,
    this.latestReport,
  });

  final int id;
  final int areaId;
  final int inspectorId;
  final int assignedById;
  final String frequency;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final AreaModel? area;
  final UserModel? inspector;
  final UserModel? assignedByUser;
  final DateTime? nextDueReportAt;
  final bool? isDueNow;
  final InspectionReportModel? latestReport;

  factory InspectorAssignmentModel.fromJson(Map<String, dynamic> json) => InspectorAssignmentModel(
        id: json['id'] as int,
        areaId: json['area_id'] as int,
        inspectorId: json['inspector_id'] as int,
        assignedById: _resolveAssignedById(json['assigned_by']),
        frequency: json['frequency'] as String,
        startDate: DateTime.parse(json['start_date'] as String),
        endDate: json['end_date'] == null ? null : DateTime.tryParse(json['end_date'] as String),
        isActive: JsonUtils.asBool(json['is_active']) ?? false,
        area: _parseArea(json['area']),
        inspector: _parseUser(json['inspector']),
        assignedByUser: _parseUser(json['assigned_by_user'] ?? json['assigned_by']),
        nextDueReportAt: JsonUtils.asDate(json['next_due_report_at']),
        isDueNow: JsonUtils.asBool(json['is_due_now']),
        latestReport: _parseReport(json['latest_report']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'area_id': areaId,
        'inspector_id': inspectorId,
        'assigned_by': assignedById,
        'frequency': frequency,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate?.toIso8601String(),
        'is_active': isActive,
        if (area != null) 'area': area!.toJson(),
        if (inspector != null) 'inspector': inspector!.toJson(),
        if (assignedByUser != null) 'assigned_by_user': assignedByUser!.toJson(),
        if (nextDueReportAt != null) 'next_due_report_at': nextDueReportAt!.toIso8601String(),
        if (isDueNow != null) 'is_due_now': isDueNow,
        if (latestReport != null) 'latest_report': latestReport!.toJson(),
      };

  static int _resolveAssignedById(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map != null) {
      return UserModel.fromJson(map).id;
    }
    return (value as num).toInt();
  }

  static AreaModel? _parseArea(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map == null) return null;
    return AreaModel.fromJson(map);
  }

  static UserModel? _parseUser(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map == null) return null;
    return UserModel.fromJson(map);
  }

  static InspectionReportModel? _parseReport(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map == null) return null;
    return InspectionReportModel.fromJson(map);
  }
}
