import 'package:flutter/foundation.dart';

import '../../inspector/application/inspector_report.dart';

class SupervisorReport {
  const SupervisorReport({
    required this.report,
    required this.status,
    required this.pendingActions,
    required this.completedActions,
    required this.comments,
  });

  final InspectorReport report;
  final String status;
  final List<SupervisorActionItem> pendingActions;
  final List<SupervisorActionItem> completedActions;
  final List<SupervisorComment> comments;
}

class SupervisorActionItem {
  const SupervisorActionItem({
    required this.id,
    required this.title,
    required this.assignee,
    required this.dueDate,
    required this.status,
  });

  final String id;
  final String title;
  final String assignee;
  final DateTime dueDate;
  final ActionStatus status;
}

enum ActionStatus { pending, inProgress, completed }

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

final demoSupervisorReports = [
  SupervisorReport(
    report: demoInspectorReports[1],
    status: 'At-Risk',
    pendingActions: [
      SupervisorActionItem(
        id: 'WO-3201',
        title: 'Pasang pompa sementara',
        assignee: 'Tim Mekanik',
        dueDate: DateTime.now().add(const Duration(days: 2)),
        status: ActionStatus.inProgress,
      ),
      SupervisorActionItem(
        id: 'WO-3202',
        title: 'Evaluasi drainase',
        assignee: 'Tim Geoteknik',
        dueDate: DateTime.now().add(const Duration(days: 4)),
        status: ActionStatus.pending,
      ),
    ],
    completedActions: [
      SupervisorActionItem(
        id: 'WO-3198',
        title: 'Inspeksi ulang area stockpile',
        assignee: 'Koordinator Lapangan',
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
        status: ActionStatus.completed,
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
    status: 'Dangerous',
    pendingActions: [
      SupervisorActionItem(
        id: 'WO-3215',
        title: 'Pasang barikade permanen',
        assignee: 'Tim Safety',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        status: ActionStatus.pending,
      ),
    ],
    completedActions: [],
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
    status: 'Safe',
    pendingActions: [],
    completedActions: [],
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

  void updateStatus(SupervisorReport target, String newStatus) {
    _reports = _reports
        .map(
          (report) => report == target
              ? SupervisorReport(
                  report: report.report,
                  status: newStatus,
                  pendingActions: report.pendingActions,
                  completedActions: report.completedActions,
                  comments: report.comments,
                )
              : report,
        )
        .toList();
    notifyListeners();
  }

  void addComment(SupervisorReport target, SupervisorComment comment) {
    _reports = _reports
        .map(
          (report) => report == target
              ? SupervisorReport(
                  report: report.report,
                  status: report.status,
                  pendingActions: report.pendingActions,
                  completedActions: report.completedActions,
                  comments: [...report.comments, comment],
                )
              : report,
        )
        .toList();
    notifyListeners();
  }

  void addAction(SupervisorReport target, SupervisorActionItem action) {
    _reports = _reports
        .map(
          (report) => report == target
              ? SupervisorReport(
                  report: report.report,
                  status: report.status,
                  pendingActions: [...report.pendingActions, action],
                  completedActions: report.completedActions,
                  comments: report.comments,
                )
              : report,
        )
        .toList();
    notifyListeners();
  }

  void updateAction({
    required SupervisorReport target,
    required SupervisorActionItem previous,
    required SupervisorActionItem updated,
  }) {
    _reports = _reports
        .map(
          (report) => report == target
              ? SupervisorReport(
                  report: report.report,
                  status: report.status,
                  pendingActions: report.pendingActions
                      .map((action) => action == previous ? updated : action)
                      .toList(),
                  completedActions: report.completedActions
                      .map((action) => action == previous ? updated : action)
                      .toList(),
                  comments: report.comments,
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
          (report) => report == target
              ? SupervisorReport(
                  report: report.report,
                  status: report.status,
                  pendingActions:
                      report.pendingActions.where((item) => item != action).toList(),
                  completedActions:
                      report.completedActions.where((item) => item != action).toList(),
                  comments: report.comments,
                )
              : report,
        )
        .toList();
    notifyListeners();
  }

  void replacePendingActions({
    required SupervisorReport target,
    required List<SupervisorActionItem> pending,
  }) {
    _reports = _reports
        .map(
          (report) => report == target
              ? SupervisorReport(
                  report: report.report,
                  status: report.status,
                  pendingActions: pending,
                  completedActions: report.completedActions,
                  comments: report.comments,
                )
              : report,
        )
        .toList();
    notifyListeners();
  }
}
