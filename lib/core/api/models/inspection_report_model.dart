import '../../utils/json_utils.dart';
import 'area_model.dart';
import 'inspector_assignment_model.dart';
import 'supervisor_review_model.dart';
import 'user_model.dart';

class InspectionReportModel {
  const InspectionReportModel({
    required this.id,
    required this.areaId,
    required this.inspectorId,
    this.assignmentId,
    required this.reportDate,
    required this.status,
    this.comment,
    this.photoPath,
    this.attachments = const [],
    this.submittedAt,
    this.area,
    this.inspector,
    this.assignment,
    this.verificationDecision,
    this.verificationSource,
    this.autoVerifiedAt,
    this.supervisorReview,
  });

  final int id;
  final int areaId;
  final int inspectorId;
  final int? assignmentId;
  final DateTime reportDate;
  final String status;
  final String? comment;
  final String? photoPath;
  final List<String> attachments;
  final DateTime? submittedAt;
  final AreaModel? area;
  final UserModel? inspector;
  final InspectorAssignmentModel? assignment;
  final String? verificationDecision;
  final String? verificationSource;
  final DateTime? autoVerifiedAt;
  final SupervisorReviewModel? supervisorReview;

  factory InspectionReportModel.fromJson(Map<String, dynamic> json) => InspectionReportModel(
        id: JsonUtils.asInt(json['id']) ?? 0,
        areaId: JsonUtils.asInt(json['area_id']) ?? 0,
        inspectorId: JsonUtils.asInt(json['inspector_id']) ?? 0,
        assignmentId: JsonUtils.asInt(json['assignment_id']),
        reportDate: JsonUtils.asDate(json['report_date']) ?? DateTime.now(),
        status: (json['status'] ?? '').toString(),
        comment: json['comment'] as String?,
        photoPath: json['photo_path'] as String?,
        attachments: JsonUtils.asStringList(json['attachments']),
        submittedAt: JsonUtils.asDate(json['submitted_at']),
        area: _parseArea(json['area']),
        inspector: _parseUser(json['inspector']),
        assignment: _parseAssignment(json['assignment']),
        verificationDecision: (json['verification_decision'] ?? json['decision'])?.toString(),
        verificationSource: (json['verification_source'] ?? '').toString(),
        autoVerifiedAt: JsonUtils.asDate(json['auto_verified_at']),
        supervisorReview: _parseSupervisorReview(json['supervisor_review']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'area_id': areaId,
        'inspector_id': inspectorId,
        'assignment_id': assignmentId,
        'report_date': reportDate.toIso8601String(),
        'status': status,
        'comment': comment,
        'photo_path': photoPath,
        'attachments': attachments,
        'submitted_at': submittedAt?.toIso8601String(),
        if (area != null) 'area': area!.toJson(),
        if (inspector != null) 'inspector': inspector!.toJson(),
        if (assignment != null) 'assignment': assignment!.toJson(),
        'verification_decision': verificationDecision,
        'verification_source': verificationSource,
        'auto_verified_at': autoVerifiedAt?.toIso8601String(),
        if (supervisorReview != null) 'supervisor_review': supervisorReview!.toJson(),
      };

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

  static InspectorAssignmentModel? _parseAssignment(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map == null) return null;
    return InspectorAssignmentModel.fromJson(map);
  }

  static SupervisorReviewModel? _parseSupervisorReview(dynamic value) {
    final map = JsonUtils.asMap(value);
    if (map == null) return null;
    return SupervisorReviewModel.fromJson(map);
  }
}
