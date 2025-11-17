import 'package:flutter/foundation.dart';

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

enum ActionPriority { critical, high, medium, low }

extension ActionPriorityLabel on ActionPriority {
  String get label {
    switch (this) {
      case ActionPriority.critical:
        return 'Critical';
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
}

class SupervisorComment {
  const SupervisorComment({
    required this.author,
    required this.note,
    required this.createdAt,
  });

  final String author;
  final String note;
  final DateTime createdAt;
}

class SupervisorReport {
  const SupervisorReport({
    required this.report,
    required this.dailyStatus,
    required this.globalStatus,
    required this.actionItems,
    required this.comments,
  });

  final InspectorReport report;
  final String dailyStatus;
  final GlobalCheckpointStatus globalStatus;
  final List<SupervisorActionItem> actionItems;
  final List<SupervisorComment> comments;

  SupervisorReport copyWith({
    String? dailyStatus,
    GlobalCheckpointStatus? globalStatus,
    List<SupervisorActionItem>? actionItems,
    List<SupervisorComment>? comments,
  }) {
    return SupervisorReport(
      report: report,
      dailyStatus: dailyStatus ?? this.dailyStatus,
      globalStatus: globalStatus ?? this.globalStatus,
      actionItems: actionItems ?? this.actionItems,
      comments: comments ?? this.comments,
    );
  }
}

final demoSupervisorReports = [
  SupervisorReport(
    report: demoInspectorReports[1],
    dailyStatus: 'At-Risk',
    globalStatus: GlobalCheckpointStatus.underInvestigation,
    actionItems: [
      SupervisorActionItem(
        id: 'WO-3201',
        title: 'Pasang pompa sementara',
        description: 'Pompa mobile untuk mengeringkan genangan sisi timur.',
        assignee: 'Tim Mekanik',
        dueDate: DateTime.now().add(const Duration(days: 2)),
        priority: ActionPriority.critical,
        status: ActionStatus.inProgress,
        updates: [
          SupervisorActionUpdate(
            author: 'Koordinator Tim Mekanik',
            note: 'Pompa tiba di lokasi, pemasangan dimulai.',
            createdAt: DateTime.now().subtract(const Duration(hours: 5)),
          ),
        ],
      ),
      SupervisorActionItem(
        id: 'WO-3202',
        title: 'Evaluasi drainase',
        description: 'Survey jalur drainase untuk desain permanen.',
        assignee: 'Tim Geoteknik',
        dueDate: DateTime.now().add(const Duration(days: 4)),
        priority: ActionPriority.high,
        status: ActionStatus.open,
        updates: const [],
      ),
    ],
    comments: [
      SupervisorComment(
        author: 'Supervisor Rudi',
        note: 'Status disesuaikan menjadi At-Risk, pending pompa.',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
    ],
  ),
  SupervisorReport(
    report: demoInspectorReports[2],
    dailyStatus: 'Dangerous',
    globalStatus: GlobalCheckpointStatus.underRepair,
    actionItems: [
      SupervisorActionItem(
        id: 'WO-3215',
        title: 'Pasang barikade permanen',
        description: 'Pasang pagar dan signage untuk menutup akses dermaga.',
        assignee: 'Tim Safety',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        priority: ActionPriority.critical,
        status: ActionStatus.waitingVerification,
        updates: [
          SupervisorActionUpdate(
            author: 'Tim Safety',
            note: 'Barikade selesai dipasang, menunggu verifikasi supervisor.',
            createdAt: DateTime.now().subtract(const Duration(hours: 2)),
            photoUrls: const ['https://picsum.photos/seed/action1/400/400'],
          ),
        ],
      ),
      SupervisorActionItem(
        id: 'WO-3218',
        title: 'Alihkan jalur alat berat',
        description: 'Re-route pergerakan alat berat menjauh dari dermaga.',
        assignee: 'Tim Operasi',
        dueDate: DateTime.now().add(const Duration(days: 3)),
        priority: ActionPriority.high,
        status: ActionStatus.inProgress,
        updates: const [],
      ),
    ],
    comments: [
      SupervisorComment(
        author: 'Supervisor Dina',
        note: 'Segera informasikan jadwal pengalihan jalur.',
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      ),
    ],
  ),
  SupervisorReport(
    report: demoInspectorReports[0],
    dailyStatus: 'Safe',
    globalStatus: GlobalCheckpointStatus.normal,
    actionItems: [
      SupervisorActionItem(
        id: 'WO-3190',
        title: 'Review data sensor lereng',
        description: 'Analisa data sensor untuk memastikan kestabilan pasca hujan.',
        assignee: 'Tim Geoteknik',
        dueDate: DateTime.now().add(const Duration(days: 5)),
        priority: ActionPriority.medium,
        status: ActionStatus.closed,
        updates: const [],
      ),
    ],
    comments: [
      SupervisorComment(
        author: 'Supervisor Budi',
        note: 'Status valid. Tetap monitor 1x per shift.',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ],
  ),
];

class SupervisorReportController extends ChangeNotifier {
  SupervisorReportController() : _reports = List.of(demoSupervisorReports);

  List<SupervisorReport> _reports;

  List<SupervisorReport> get reports => List.unmodifiable(_reports);

  void updateDailyStatus(SupervisorReport target, String newStatus) {
    _reports = _reports
        .map(
          (report) => report.report.id == target.report.id
              ? report.copyWith(dailyStatus: newStatus)
              : report,
        )
        .toList();
    notifyListeners();
  }

  void updateGlobalStatus(SupervisorReport target, GlobalCheckpointStatus status) {
    _reports = _reports
        .map(
          (report) => report.report.id == target.report.id
              ? report.copyWith(globalStatus: status)
              : report,
        )
        .toList();
    notifyListeners();
  }

  void addComment(SupervisorReport target, SupervisorComment comment) {
    _reports = _reports
        .map(
          (report) => report.report.id == target.report.id
              ? report.copyWith(comments: [...report.comments, comment])
              : report,
        )
        .toList();
    notifyListeners();
  }

  void addAction(SupervisorReport target, SupervisorActionItem action) {
    _reports = _reports
        .map(
          (report) => report.report.id == target.report.id
              ? report.copyWith(actionItems: [...report.actionItems, action])
              : report,
        )
        .toList();
    notifyListeners();
  }

  void updateAction({
    required SupervisorReport target,
    required SupervisorActionItem updated,
  }) {
    _reports = _reports
        .map(
          (report) => report.report.id == target.report.id
              ? report.copyWith(
                  actionItems: report.actionItems
                      .map((action) => action.id == updated.id ? updated : action)
                      .toList(),
                )
              : report,
        )
        .toList();
    notifyListeners();
  }

  void removeAction({
    required SupervisorReport target,
    required SupervisorActionItem action,
  }) {
    _reports = _reports
        .map(
          (report) => report.report.id == target.report.id
              ? report.copyWith(
                  actionItems:
                      report.actionItems.where((item) => item.id != action.id).toList(),
                )
              : report,
        )
        .toList();
    notifyListeners();
  }
}
