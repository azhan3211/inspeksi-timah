import 'package:flutter/foundation.dart';

import '../../../core/api/inspeksi_timah_api.dart';
import '../../../core/api/models/action_task_model.dart';
import '../../../core/api/models/action_task_update_model.dart';
import '../../../core/api/models/inspection_report_model.dart';
import '../../../core/api/models/supervisor_review_model.dart';
import '../../../core/api/models/user_model.dart';
import '../../inspector/application/inspector_report.dart';

enum GlobalCheckpointStatus { normal, underInvestigation, underRepair, closed }

extension GlobalCheckpointStatusLabel on GlobalCheckpointStatus {
  String get label {
    switch (this) {
      case GlobalCheckpointStatus.normal:
        return 'Normal';
      case GlobalCheckpointStatus.underInvestigation:
        return 'Under Investigation';
      case GlobalCheckpointStatus.underRepair:
        return 'Under Repair';
      case GlobalCheckpointStatus.closed:
        return 'Closed';
    }
  }
}

enum ActionPriority { high, medium, low }

extension ActionPriorityLabel on ActionPriority {
  String get label {
    switch (this) {
      case ActionPriority.high:
        return 'High';
      case ActionPriority.medium:
        return 'Medium';
      case ActionPriority.low:
        return 'Low';
    }
  }
}

enum ActionStatus { open, inProgress, waitingVerification, completed, verified, closed }

extension ActionStatusLabel on ActionStatus {
  String get label {
    switch (this) {
      case ActionStatus.open:
        return 'Open';
      case ActionStatus.inProgress:
        return 'In Progress';
      case ActionStatus.waitingVerification:
        return 'Waiting Verification';
      case ActionStatus.completed:
        return 'Completed';
      case ActionStatus.verified:
        return 'Verified';
      case ActionStatus.closed:
        return 'Closed';
    }
  }
}

class SupervisorActionUpdate {
  const SupervisorActionUpdate({
    required this.author,
    required this.note,
    required this.createdAt,
    this.photoUrls = const [],
  });

  final String author;
  final String note;
  final DateTime createdAt;
  final List<String> photoUrls;

  factory SupervisorActionUpdate.fromModel(ActionTaskUpdateModel model) {
    return SupervisorActionUpdate(
      author: model.user?.name ?? 'Action Team',
      note: model.notes ?? '-',
      createdAt: model.createdAt ?? DateTime.now(),
      photoUrls: model.attachmentPath == null ? const [] : [model.attachmentPath!],
    );
  }
}

class SupervisorActionItem {
  const SupervisorActionItem({
    required this.id,
    required this.title,
    required this.description,
    required this.assignee,
    required this.dueDate,
    required this.priority,
    required this.status,
    this.updates = const [],
  });

  final String id;
  final String title;
  final String description;
  final String assignee;
  final DateTime dueDate;
  final ActionPriority priority;
  final ActionStatus status;
  final List<SupervisorActionUpdate> updates;

  SupervisorActionItem copyWith({
    String? title,
    String? description,
    String? assignee,
    DateTime? dueDate,
    ActionPriority? priority,
    ActionStatus? status,
    List<SupervisorActionUpdate>? updates,
  }) {
    return SupervisorActionItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      assignee: assignee ?? this.assignee,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      updates: updates ?? this.updates,
    );
  }

  factory SupervisorActionItem.fromModel(ActionTaskModel model) {
    final parsed = _splitInstructions(model.instructions);
    final assigneeUser = model.assignedTo;
    final assignee = () {
      if (assigneeUser != null && assigneeUser.name.isNotEmpty) {
        final suffix = assigneeUser.actionTeamType;
        return suffix == null || suffix.isEmpty
            ? assigneeUser.name
            : '${assigneeUser.name} – ${assigneeUser.actionTeamType}';
      }
      final assigneeId = model.assignedToId;
      if (assigneeId != null) {
        return 'User #$assigneeId';
      }
      return 'Unassigned';
    }();

    return SupervisorActionItem(
      id: model.id.toString(),
      title: parsed.$1,
      description: parsed.$2,
      assignee: assignee,
      dueDate: model.dueDate ?? DateTime.now(),
      priority: _priorityFromString(model.priority),
      status: _statusFromString(model.status),
      updates: model.updates.map(SupervisorActionUpdate.fromModel).toList(),
    );
  }
}

class SupervisorComment {
  const SupervisorComment({
    required this.author,
    required this.note,
    required this.createdAt,
    required this.decision,
  });

  final String author;
  final String note;
  final DateTime createdAt;
  final String decision;

  factory SupervisorComment.fromReview(SupervisorReviewModel review) {
    return SupervisorComment(
      author: review.supervisor?.name ?? 'Supervisor',
      note: review.notes ?? '-',
      createdAt: review.reviewedAt ?? DateTime.now(),
      decision: review.decision,
    );
  }
}

class SupervisorReport {
  const SupervisorReport({
    required this.model,
    required this.report,
    required this.dailyStatus,
    required this.globalStatus,
    required this.actionItems,
    required this.comments,
  });

  final InspectionReportModel model;
  final InspectorReport report;
  final String dailyStatus;
  final GlobalCheckpointStatus globalStatus;
  final List<SupervisorActionItem> actionItems;
  final List<SupervisorComment> comments;

  factory SupervisorReport.fromModel({
    required InspectionReportModel model,
    List<ActionTaskModel> actions = const [],
  }) {
    final inspectorReport = InspectorReport.fromModel(model);
    final review = model.supervisorReview;
    final decision = review?.decision ?? model.verificationDecision;
    return SupervisorReport(
      model: model,
      report: inspectorReport,
      dailyStatus: inspectorReport.statusLabel,
      globalStatus: _globalFromDecision(decision),
      actionItems: actions.map(SupervisorActionItem.fromModel).toList(),
      comments: review == null ? const [] : [SupervisorComment.fromReview(review)],
    );
  }
}

class SupervisorActionAssignee {
  const SupervisorActionAssignee({
    required this.id,
    required this.name,
    this.teamType,
  });

  final int id;
  final String name;
  final String? teamType;

  String get label => teamType == null || teamType!.isEmpty ? name : '$name – $teamType';

  factory SupervisorActionAssignee.fromUser(UserModel user) {
    return SupervisorActionAssignee(
      id: user.id,
      name: user.name,
      teamType: user.actionTeamType,
    );
  }
}

class SupervisorReportController extends ChangeNotifier {
  SupervisorReportController({required this.api});

  final InspeksiTimahApi api;

  List<SupervisorReport> _reports = const [];
  List<SupervisorActionAssignee> _assignees = const [];
  bool _isLoading = false;
  bool _assigneeLoading = false;
  Object? _error;

  List<SupervisorReport> get reports => List.unmodifiable(_reports);
  List<SupervisorActionAssignee> get assignees => List.unmodifiable(_assignees);
  bool get isLoading => _isLoading;
  bool get isAssigneeLoading => _assigneeLoading;
  Object? get error => _error;

  Future<void> refreshReports() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final reportResponse =
          await api.listInspectionReports(filters: {'per_page': 50, 'order': 'desc'});
      final actionMap = <int, List<ActionTaskModel>>{};
      for (final model in reportResponse.data) {
        final actionResponse = await api.listActionTasks(filters: {
          'per_page': 50,
          'inspection_report_id': model.id,
        });
        actionMap[model.id] = actionResponse.data;
      }
      _reports = reportResponse.data
          .map(
            (model) => SupervisorReport.fromModel(
              model: model,
              actions: actionMap[model.id] ?? const [],
            ),
          )
          .toList();
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshAssignees() async {
    if (_assigneeLoading) return;
    _assigneeLoading = true;
    notifyListeners();
    try {
      final response = await api.listUsers(filters: {'per_page': 200, 'role_id': 4});
      _assignees = response.data.map(SupervisorActionAssignee.fromUser).toList();
    } catch (_) {
      // keep previous values
    } finally {
      _assigneeLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitReview({
    required SupervisorReport report,
    required String decision,
    String? notes,
  }) async {
    await api.createSupervisorReview({
      'inspection_report_id': report.model.id,
      'decision': decision,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
    await refreshReports();
  }

  Future<SupervisorActionItem?> createAction({
    required SupervisorReport report,
    required String title,
    required String description,
    required ActionPriority priority,
    required DateTime dueDate,
    SupervisorActionAssignee? assignee,
  }) async {
    final payload = <String, dynamic>{
      'inspection_report_id': report.model.id,
      'area_id': report.model.areaId,
      'instructions': _composeInstructions(title, description),
      'priority': _priorityToString(priority),
      'due_date': _dateOnly(dueDate),
    };
    if (assignee != null) {
      payload['assigned_to'] = assignee.id;
    }
    final created = await api.createActionTask(payload);
    await refreshReports();
    return SupervisorActionItem.fromModel(created);
  }

  Future<void> deleteAction({
    required int actionTaskId,
  }) async {
    await api.deleteActionTask(actionTaskId);
    await refreshReports();
  }

  SupervisorReport? findByReportId(String id) {
    try {
      return _reports.firstWhere((report) => report.report.id == id);
    } catch (_) {
      return null;
    }
  }
}

String _composeInstructions(String title, String description) {
  final buffer = StringBuffer(title.trim());
  final detail = description.trim();
  if (detail.isNotEmpty) {
    buffer.writeln('\n');
    buffer.writeln(detail);
  }
  return buffer.toString();
}

String _dateOnly(DateTime date) {
  final normalized = DateTime(date.year, date.month, date.day);
  final month = normalized.month.toString().padLeft(2, '0');
  final day = normalized.day.toString().padLeft(2, '0');
  return '${normalized.year}-$month-$day';
}

ActionPriority _priorityFromString(String value) {
  switch (value) {
    case 'high':
      return ActionPriority.high;
    case 'low':
      return ActionPriority.low;
    default:
      return ActionPriority.medium;
  }
}

String _priorityToString(ActionPriority priority) {
  switch (priority) {
    case ActionPriority.high:
      return 'high';
    case ActionPriority.medium:
      return 'medium';
    case ActionPriority.low:
      return 'low';
  }
}

ActionStatus _statusFromString(String value) {
  switch (value) {
    case 'pending':
      return ActionStatus.open;
    case 'in_progress':
      return ActionStatus.inProgress;
    case 'waiting_verification':
      return ActionStatus.waitingVerification;
    case 'completed':
      return ActionStatus.completed;
    case 'verified':
      return ActionStatus.verified;
    case 'closed':
      return ActionStatus.closed;
    default:
      return ActionStatus.open;
  }
}

GlobalCheckpointStatus _globalFromDecision(String? decision) {
  switch (decision) {
    case 'approved':
      return GlobalCheckpointStatus.normal;
    case 'needs_action':
      return GlobalCheckpointStatus.underInvestigation;
    case 'auto_verified':
      return GlobalCheckpointStatus.underRepair;
    case 'rejected':
      return GlobalCheckpointStatus.closed;
    default:
      return GlobalCheckpointStatus.underInvestigation;
  }
}

(String, String) _splitInstructions(String instructions) {
  final trimmed = instructions.trim();
  if (trimmed.isEmpty) return ('Action Task', '-');
  final separatorIndex = trimmed.indexOf('\n');
  if (separatorIndex == -1) {
    return (trimmed, trimmed);
  }
  final title = trimmed.substring(0, separatorIndex).trim();
  final body = trimmed.substring(separatorIndex).trim();
  return (title.isEmpty ? 'Action Task' : title, body.isEmpty ? trimmed : body);
}
