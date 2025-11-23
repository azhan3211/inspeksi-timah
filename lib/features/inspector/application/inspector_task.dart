import '../../../core/api/models/inspector_assignment_model.dart';

class InspectorTask {
  const InspectorTask({
    required this.id,
    required this.areaId,
    required this.title,
    required this.location,
    required this.shift,
    required this.statusLabel,
    required this.statusColor,
    required this.isInspected,
    required this.hasNotification,
    required this.isDueNow,
    this.nextDueDate,
    this.latestReportDate,
    this.latestReportStatus,
    this.latestVerificationDecision,
    this.latestVerificationSource,
    this.latestVerificationLabel,
    this.latestVerificationColor,
    this.latestReportComment,
    this.latestReportPhotoPath,
    this.latestReportAttachments = const [],
    this.latestReportSubmittedAt,
  });

  final int id;
  final int areaId;
  final String title;
  final String location;
  final String shift;
  final String statusLabel;
  final int statusColor;
  final bool isInspected;
  final bool hasNotification;
  final bool isDueNow;
  final DateTime? nextDueDate;
  final DateTime? latestReportDate;
  final String? latestReportStatus;
  final String? latestVerificationDecision;
  final String? latestVerificationSource;
  final String? latestVerificationLabel;
  final int? latestVerificationColor;
  final String? latestReportComment;
  final String? latestReportPhotoPath;
  final List<String> latestReportAttachments;
  final DateTime? latestReportSubmittedAt;

  factory InspectorTask.fromAssignment(InspectorAssignmentModel assignment) {
    final areaName = assignment.area?.name ?? 'Area ${assignment.areaId}';
    final metadataGps = assignment.area?.metadata?['gps'];
    final location =
        _stringFromDynamic(metadataGps) ?? assignment.area?.code ?? '-';
    final shift = assignment.frequency == 'daily' ? 'Shift Harian' : 'Shift Mingguan';
    final latestReport = assignment.latestReport;
    final isDueNow = assignment.isDueNow ?? (latestReport == null);
    final isCompleted = latestReport != null && !isDueNow;
    final latestStatusLabel =
        latestReport == null ? null : _mapReportStatus(latestReport.status);
    final latestDecision = latestReport?.verificationDecision;
    final latestReportTime = latestReport?.submittedAt ?? latestReport?.reportDate;
    final derivedStatusLabel = () {
      if (isCompleted && latestStatusLabel != null) {
        return latestStatusLabel;
      }
      return isDueNow ? 'Pending' : 'Completed';
    }();
    final derivedStatusColor = () {
      if (isCompleted && latestReport != null) {
        return _mapReportStatusColor(latestReport.status);
      }
      return isDueNow ? 0xFFF5A623 : 0xFF2ECC71;
    }();

    return InspectorTask(
      id: assignment.id,
      areaId: assignment.areaId,
      title: areaName,
      location: location,
      shift: shift,
      statusLabel: derivedStatusLabel,
      statusColor: derivedStatusColor,
      isInspected: isCompleted,
      hasNotification: isDueNow,
      isDueNow: isDueNow,
      nextDueDate: assignment.nextDueReportAt,
      latestReportDate: latestReportTime,
      latestReportStatus: latestStatusLabel,
      latestVerificationDecision: latestDecision,
      latestVerificationSource: latestReport?.verificationSource,
      latestVerificationLabel:
          latestDecision == null ? null : _mapDecisionLabel(latestDecision),
      latestVerificationColor:
          latestDecision == null ? null : _mapDecisionColor(latestDecision),
      latestReportComment: latestReport?.comment,
      latestReportPhotoPath: latestReport?.photoPath,
      latestReportAttachments: latestReport?.attachments ?? const [],
      latestReportSubmittedAt: latestReport?.submittedAt,
    );
  }
}

String? _stringFromDynamic(dynamic value) {
  if (value == null) return null;
  final stringValue = value.toString().trim();
  if (stringValue.isEmpty || stringValue == 'null') return null;
  return stringValue;
}

String _mapReportStatus(String status) {
  switch (status) {
    case 'safe':
      return 'Safe';
    case 'dangerous':
      return 'Dangerous';
    case 'at_risk':
      return 'At-Risk';
    default:
      return status;
  }
}

int _mapReportStatusColor(String status) {
  switch (status) {
    case 'safe':
      return 0xFF2ECC71;
    case 'dangerous':
      return 0xFFE74C3C;
    case 'at_risk':
      return 0xFFF5A623;
    default:
      return 0xFF3498DB;
  }
}

String _mapDecisionLabel(String decision) {
  switch (decision) {
    case 'approved':
    case 'accept':
      return 'Approved';
    case 'rejected':
    case 'reject':
      return 'Rejected';
    case 'needs_action':
      return 'Needs Action';
    case 'auto_verified':
      return 'Auto-Verified';
    default:
      final normalized = decision.replaceAll('_', ' ').trim();
      if (normalized.isEmpty) return 'Unknown';
      return normalized[0].toUpperCase() + normalized.substring(1);
  }
}

int _mapDecisionColor(String decision) {
  switch (decision) {
    case 'approved':
    case 'accept':
      return 0xFF2ECC71;
    case 'rejected':
    case 'reject':
      return 0xFFE74C3C;
    case 'needs_action':
      return 0xFFF5A623;
    case 'auto_verified':
      return 0xFF3498DB;
    default:
      return 0xFF95A5A6;
  }
}
